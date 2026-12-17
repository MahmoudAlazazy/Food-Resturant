'use strict';

const config = require('../config');
const ApiError = require('../errors/ApiError');

/**
 * Reading a photographed menu page.
 *
 * One image in, one structured reading out: the sections, the dishes as printed,
 * the prices as printed, and where each dish's own picture sits on the page.
 * The model is asked for a schema, not prose, so the answer can be checked field
 * by field and shown to the merchant for correction.
 *
 * The key lives only in the environment. Without it the endpoint says so
 * plainly instead of returning a made-up reading.
 */

const ENDPOINT = 'https://generativelanguage.googleapis.com/v1beta/models';
/** Published Gemini 2.5 Flash prices, per million tokens, used for the cost line. */
const PRICE_PER_MILLION = { input: 0.3, output: 2.5 };

const INSTRUCTIONS = `You read a photographed paper restaurant menu and return it as data.

Rules:
- Copy every name exactly as printed. Keep Arabic in Arabic: never translate, transliterate or "fix" spelling.
- Prices stay as printed, in priceText, digits and all (٤٥ or 45 or ٤٥٫٠٠). Do not convert them.
- A dish belongs to the section heading above it (المقبلات، المشويات، العصائر...). If the page has no section headings, use one section named "المنيو".
- Sizes: only when the menu prints one dish in more than one portion, each with its own price (صغير/وسط/كبير، نص/كامل). Put the portion label in label and its printed price in priceText. A single price for a dish is priceText on the dish, not a size.
- photo: only when that dish has its own picture printed on this page. Return the tightest box around that picture alone, as fractions of the whole image (0 to 1, x and y from the top-left). Never include text, borders, or another dish's picture. If the dish has no picture, leave photo out.
- confidence: 0 to 1, how sure you are of this dish's name and price together.
- uncertain: list the fields you are not sure of, from ["name","price","sizes","description"].
- If the page is too blurred, too dark, glared or cut off to read reliably, set readable false, give a short reason, and return no sections. Do not guess a page you cannot read.`;

const SCHEMA = {
  type: 'OBJECT',
  properties: {
    readable: { type: 'BOOLEAN' },
    unreadableReason: { type: 'STRING' },
    categories: {
      type: 'ARRAY',
      items: {
        type: 'OBJECT',
        properties: {
          name: { type: 'STRING' },
          dishes: {
            type: 'ARRAY',
            items: {
              type: 'OBJECT',
              properties: {
                name: { type: 'STRING' },
                description: { type: 'STRING' },
                priceText: { type: 'STRING' },
                sizes: {
                  type: 'ARRAY',
                  items: {
                    type: 'OBJECT',
                    properties: {
                      label: { type: 'STRING' },
                      priceText: { type: 'STRING' },
                    },
                    required: ['label', 'priceText'],
                  },
                },
                photo: {
                  type: 'OBJECT',
                  properties: {
                    x: { type: 'NUMBER' },
                    y: { type: 'NUMBER' },
                    width: { type: 'NUMBER' },
                    height: { type: 'NUMBER' },
                  },
                  required: ['x', 'y', 'width', 'height'],
                },
                confidence: { type: 'NUMBER' },
                uncertain: { type: 'ARRAY', items: { type: 'STRING' } },
              },
              required: ['name'],
            },
          },
        },
        required: ['name', 'dishes'],
      },
    },
  },
  required: ['readable', 'categories'],
};

const vision = {
  get configured() {
    return config.geminiApiKey.trim().length > 0;
  },

  get model() {
    return config.menuVisionModel;
  },

  /** What one reading cost, from the tokens the API reported. */
  cost(usage) {
    if (!usage) return null;
    const input = Number(usage.promptTokenCount ?? 0);
    const output = Number(usage.candidatesTokenCount ?? 0);
    return {
      inputTokens: input,
      outputTokens: output,
      usd: Number(
        ((input * PRICE_PER_MILLION.input + output * PRICE_PER_MILLION.output) / 1_000_000).toFixed(6),
      ),
    };
  },

  /**
   * @returns {Promise<{reading:object, usage:object|null}>}
   */
  async readMenuPage({ bytes, mimeType }, { timeoutMs = 90000 } = {}) {
    if (!this.configured) {
      throw new ApiError(
        503,
        'vision_not_configured',
        'Menu reading is not configured on this server yet',
      );
    }

    const body = {
      contents: [
        {
          role: 'user',
          parts: [
            { text: INSTRUCTIONS },
            { inline_data: { mime_type: mimeType, data: Buffer.from(bytes).toString('base64') } },
          ],
        },
      ],
      generationConfig: {
        temperature: 0,
        responseMimeType: 'application/json',
        responseSchema: SCHEMA,
      },
    };

    const url = `${ENDPOINT}/${encodeURIComponent(this.model)}:generateContent`;
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    let response;
    try {
      response = await fetch(url, {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-goog-api-key': config.geminiApiKey },
        body: JSON.stringify(body),
        signal: controller.signal,
      });
    } catch (error) {
      throw new ApiError(
        502,
        error.name === 'AbortError' ? 'vision_timeout' : 'vision_unreachable',
        error.name === 'AbortError'
          ? 'Reading the menu page took too long'
          : 'The menu reader could not be reached',
      );
    } finally {
      clearTimeout(timer);
    }

    const payload = await response.json().catch(() => null);
    if (!response.ok) {
      const message = payload?.error?.message ?? `HTTP ${response.status}`;
      throw new ApiError(502, 'vision_failed', `The menu reader failed: ${message}`);
    }

    const text = payload?.candidates?.[0]?.content?.parts
      ?.map((part) => part.text ?? '')
      .join('')
      .trim();
    if (!text) {
      throw new ApiError(502, 'vision_empty', 'The menu reader returned nothing for this page');
    }

    let reading;
    try {
      reading = JSON.parse(text);
    } catch (error) {
      throw new ApiError(502, 'vision_unreadable_output', 'The menu reader answered in a shape we cannot read');
    }
    return { reading, usage: this.cost(payload.usageMetadata) };
  },
};

module.exports = vision;
