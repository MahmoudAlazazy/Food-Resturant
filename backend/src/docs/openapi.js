'use strict';

/** Minimal OpenAPI description served at /docs.json. */
const UNAUTHORIZED = {
  description: 'no session token, or the token is invalid or expired',
  content: {
    'application/json': {
      example: { error: { code: 'token_missing', message: 'Sign in to continue', details: [] } },
    },
  },
};

const openapi = {
  openapi: '3.0.3',
  info: { title: 'Madar Food API', version: '1.0.0' },
  servers: [{ url: '/' }],
  paths: {
    '/health': { get: { summary: 'Liveness', responses: { 200: { description: 'ok' } } } },
    '/api/home': { get: { summary: 'Home feed', responses: { 200: { description: 'ok' } } } },
    '/api/categories': { get: { summary: 'Categories', responses: { 200: { description: 'ok' } } } },
    '/api/restaurants': {
      get: {
        summary: 'Restaurants',
        parameters: [
          { name: 'q', in: 'query', schema: { type: 'string' } },
          { name: 'categoryId', in: 'query', schema: { type: 'string' } },
        ],
        responses: { 200: { description: 'ok' } },
      },
    },
    '/api/restaurants/{id}': {
      get: {
        summary: 'One restaurant with its menu',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 404: { description: 'not found' } },
      },
    },
    '/api/dishes': {
      get: {
        summary: 'Dishes',
        parameters: [
          { name: 'restaurantId', in: 'query', schema: { type: 'string' } },
          { name: 'categoryId', in: 'query', schema: { type: 'string' } },
          { name: 'q', in: 'query', schema: { type: 'string' } },
        ],
        responses: { 200: { description: 'ok' } },
      },
    },
    '/api/dishes/{id}': {
      get: {
        summary: 'One dish',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 404: { description: 'not found' } },
      },
    },
    '/api/offers': { get: { summary: 'Offers', responses: { 200: { description: 'ok' } } } },
    '/api/locations': {
      get: { summary: 'Governorates and their centres', responses: { 200: { description: 'ok' } } },
    },
    '/api/me': {
      get: { summary: 'Profile', security: [{ BearerAuth: [] }], responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED } },
      patch: { summary: 'Update profile', security: [{ BearerAuth: [] }], responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED } },
    },
    '/api/me/addresses': {
      get: { summary: 'Addresses', security: [{ BearerAuth: [] }], responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED } },
      post: {
        summary: 'Save an address',
        security: [{ BearerAuth: [] }],
        responses: { 201: { description: 'created' }, 400: { description: 'bad request' }, 401: UNAUTHORIZED },
      },
    },
    '/api/me/addresses/{id}': {
      patch: {
        summary: 'Update an address, or make it the default',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 400: { description: 'bad request' }, 401: UNAUTHORIZED, 404: { description: 'not found' } },
      },
      delete: {
        summary: 'Delete an address',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 204: { description: 'deleted' }, 401: UNAUTHORIZED, 404: { description: 'not found' } },
      },
    },
    '/api/me/payment-methods': {
      get: { summary: 'Payment methods', security: [{ BearerAuth: [] }], responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED } },
      post: {
        summary: 'Add cash on delivery or a saved card',
        security: [{ BearerAuth: [] }],
        responses: { 201: { description: 'created' }, 400: { description: 'bad request' }, 401: UNAUTHORIZED },
      },
    },
    '/api/me/payment-methods/{id}': {
      patch: {
        summary: 'Rename a payment method, or make it the default',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 400: { description: 'bad request' }, 401: UNAUTHORIZED, 404: { description: 'not found' } },
      },
      delete: {
        summary: 'Remove a payment method',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 204: { description: 'deleted' }, 401: UNAUTHORIZED, 404: { description: 'not found' } },
      },
    },
    '/api/admin/governorates': {
      get: { summary: 'Governorates (admin)', security: [{ AdminKey: [] }], responses: { 200: { description: 'ok' }, 401: { description: 'missing or wrong X-Admin-Key' } } },
      post: { summary: 'Add a governorate', security: [{ AdminKey: [] }], responses: { 201: { description: 'created' }, 400: { description: 'bad request' }, 401: { description: 'missing or wrong X-Admin-Key' } } },
    },
    '/api/admin/governorates/{id}': {
      patch: { summary: 'Change a governorate', security: [{ AdminKey: [] }], parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }], responses: { 200: { description: 'ok' }, 400: { description: 'bad request' }, 404: { description: 'not found' } } },
      delete: { summary: 'Delete a governorate', security: [{ AdminKey: [] }], parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }], responses: { 204: { description: 'deleted' }, 404: { description: 'not found' } } },
    },
    '/api/admin/centers': {
      post: { summary: 'Add a centre to a governorate', security: [{ AdminKey: [] }], responses: { 201: { description: 'created' }, 400: { description: 'bad request' }, 401: { description: 'missing or wrong X-Admin-Key' } } },
    },
    '/api/admin/centers/{id}': {
      patch: { summary: 'Change a centre', security: [{ AdminKey: [] }], parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }], responses: { 200: { description: 'ok' }, 400: { description: 'bad request' }, 404: { description: 'not found' } } },
      delete: { summary: 'Delete a centre', security: [{ AdminKey: [] }], parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }], responses: { 204: { description: 'deleted' }, 404: { description: 'not found' } } },
    },
    '/api/admin/orders': {
      get: {
        summary: 'List orders for the POS, newest first',
        security: [{ AdminKey: [] }],
        parameters: [
          { name: 'status', in: 'query', schema: { type: 'string', enum: ['preparing', 'on_the_way', 'delivered'] } },
          { name: 'restaurantId', in: 'query', schema: { type: 'string' } },
          { name: 'page', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 1000000, default: 1 } },
          { name: 'pageSize', in: 'query', schema: { type: 'integer', minimum: 1, maximum: 100, default: 20 } },
        ],
        responses: {
          200: { description: '`data` contains items, page, pageSize, total, and totalPages. Each item includes a unique admin `id` and a display `orderNumber`, customerName, customerPhone, deliveryAddress, paymentMethodLabel, status, restaurant, item count, and EGP totals.' },
          400: { description: 'Invalid query' },
          401: { description: 'Missing or invalid X-Admin-Key' },
        },
      },
    },
    '/api/admin/orders/{id}': {
      get: {
        summary: 'Read one POS order with its items',
        description: 'Use the admin ID returned by the order list. A plain order number is accepted only if unique. The response carries the customer name and phone, the delivery address and the payment method label, plus the item lines and EGP totals.',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'Order summary and item lines' }, 401: { description: 'Missing or invalid X-Admin-Key' }, 404: { description: 'Order not found' }, 409: { description: 'Ambiguous order number; use the admin ID from the list' } },
      },
    },
    '/api/admin/stats': {
      get: {
        summary: 'POS order counts, delivered food sales, and top dishes',
        description: 'Counts reflect orders in the current store. Revenue sums delivered items only and excludes delivery fees. This is not a payment settlement total. The top ten dishes are ranked by delivered quantity.',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'restaurantId', in: 'query', schema: { type: 'string' } }],
        responses: { 200: { description: '`data` contains orderCount, counts by status, revenueEgp and topDishes (dishId, name, quantity, revenueEgp)' }, 400: { description: 'Invalid query' }, 401: { description: 'Missing or invalid X-Admin-Key' } },
      },
    },
    '/api/admin/orders/{id}/status': {
      patch: {
        summary: 'Move an order to another status',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['status'],
                properties: {
                  status: { type: 'string', enum: ['preparing', 'on_the_way', 'delivered'] },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'ok' }, 400: { description: 'bad request' }, 404: { description: 'not found' } },
      },
    },
    '/api/me/orders': {
      get: {
        summary: 'Orders',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'status', in: 'query', schema: { type: 'string', enum: ['active', 'past'] } }],
        responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED },
      },
    },
    '/api/me/cart': {
      get: { summary: 'Cart', security: [{ BearerAuth: [] }], responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED } },
      put: { summary: 'Replace the cart', security: [{ BearerAuth: [] }], responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED } },
    },
    '/api/orders': {
      post: { summary: 'Place an order', security: [{ BearerAuth: [] }], responses: { 201: { description: 'created' }, 401: UNAUTHORIZED } },
    },
    '/api/orders/{id}/cancel': {
      post: {
        summary: 'Call off an order that has not gone out yet',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED, 404: { description: 'not found' }, 409: { description: 'the order already left the kitchen' } },
      },
    },
    '/api/orders/{id}': {
      get: {
        summary: 'One order',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED, 404: { description: 'not found' } },
      },
    },
    '/api/auth/login': {
      post: {
        summary: 'Sign in',
        description: 'Returns `{ user, token }`; send the token as `Authorization: Bearer <token>`.',
        responses: { 200: { description: 'ok' }, 401: { description: 'wrong email or password' } },
      },
    },
    '/api/auth/register': { post: { summary: 'Create account', responses: { 201: { description: 'created' } } } },
    '/api/auth/forgot-password': { post: { summary: 'Send a code', responses: { 200: { description: 'ok' } } } },
    '/api/auth/verify-code': { post: { summary: 'Check a code', responses: { 200: { description: 'ok' } } } },
    '/api/auth/reset-password': { post: { summary: 'Set a new password', responses: { 200: { description: 'ok' } } } },
    '/api/restaurant/auth/register': {
      post: {
        summary: 'Create the restaurant account that manages the catalog',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: { restaurantName: 'Madar Kitchen', email: 'owner@madar.food', password: 'at-least-8-chars' },
            },
          },
        },
        responses: {
          201: { description: 'account created, returns a session token and the account with the restaurantId it now owns' },
          409: { description: 'an account with this email already exists' },
        },
      },
    },
    '/api/restaurant/auth/login': {
      post: {
        summary: 'Sign a restaurant account in',
        requestBody: {
          required: true,
          content: {
            'application/json': { example: { email: 'owner@madar.food', password: 'at-least-8-chars' } },
          },
        },
        responses: { 200: { description: 'session token' }, 401: { description: 'email or password is not correct' } },
      },
    },
    '/api/restaurant/auth/me': {
      get: {
        summary: 'The signed-in restaurant account',
        security: [{ bearerAuth: [] }],
        responses: { 200: { description: 'ok' }, 401: UNAUTHORIZED },
      },
    },
    '/api/uploads': {
      post: {
        summary: 'Upload a product image (JPG, PNG or WEBP up to 5MB)',
        security: [{ bearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'multipart/form-data': {
              schema: { type: 'object', properties: { file: { type: 'string', format: 'binary' } } },
            },
          },
        },
        responses: {
          201: { description: 'the stored image url' },
          400: { description: 'missing file, wrong type, or larger than 5MB' },
          401: UNAUTHORIZED,
        },
      },
    },
    '/api/uploads/{file}': {
      get: {
        summary: 'One uploaded image',
        parameters: [{ name: 'file', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'the image bytes' }, 404: { description: 'not found' } },
      },
    },
    '/api/admin/dishes': {
      get: {
        summary: 'Every dish, including the hidden ones',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'includeHidden', in: 'query', schema: { type: 'boolean' } }],
        responses: {
          200: { description: 'ok', content: { 'application/json': { example: { data: [{ id: 'margherita', name: 'Margherita', priceEgp: 640, isAvailable: true }] } } } },
          401: { description: 'missing or wrong X-Admin-Key' },
        },
      },
      post: {
        summary: 'Create a dish',
        security: [{ AdminKey: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: {
                id: 'chicken-tikka',
                name: 'Chicken Tikka',
                restaurantId: 'maison-grill',
                categoryId: 'cat-burger',
                priceEgp: 1200,
                description: 'Grilled chicken skewers',
                image: 'https://madar-food-api.onrender.com/images/dishes/chicken-tikka.jpg',
                isAvailable: true,
              },
            },
          },
        },
        responses: {
          201: { description: 'created' },
          400: { description: 'validation_failed, restaurant_not_found, category_not_found, invalid_price_pair' },
          401: { description: 'missing or wrong X-Admin-Key' },
          409: { description: 'dish_exists' },
        },
      },
    },
    '/api/admin/dishes/{id}': {
      patch: {
        summary: 'Change one dish (only the fields you send)',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: {
          required: true,
          content: { 'application/json': { example: { priceEgp: 700, isAvailable: false } } },
        },
        responses: {
          200: { description: 'ok' },
          400: { description: 'validation_failed, restaurant_not_found, category_not_found, invalid_price_pair' },
          401: { description: 'missing or wrong X-Admin-Key' },
          404: { description: 'dish_not_found' },
        },
      },
      delete: {
        summary: 'Delete a dish',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 204: { description: 'deleted' }, 401: { description: 'missing or wrong X-Admin-Key' }, 404: { description: 'dish_not_found' } },
      },
    },
    '/api/admin/categories': {
      get: { summary: 'Categories (admin)', security: [{ AdminKey: [] }], parameters: [{ name: 'includeHidden', in: 'query', schema: { type: 'boolean' } }], responses: { 200: { description: 'ok' }, 401: { description: 'missing or wrong X-Admin-Key' } } },
      post: {
        summary: 'Create a category',
        security: [{ AdminKey: [] }],
        requestBody: { required: true, content: { 'application/json': { example: { id: 'cat-sushi', name: 'Sushi', icon: 'noodles' } } } },
        responses: { 201: { description: 'created' }, 400: { description: 'validation_failed' }, 401: { description: 'missing or wrong X-Admin-Key' }, 409: { description: 'category_exists' } },
      },
    },
    '/api/admin/categories/{id}': {
      patch: {
        summary: 'Change one category',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: { required: true, content: { 'application/json': { example: { name: 'Sushi bar' } } } },
        responses: { 200: { description: 'ok' }, 400: { description: 'validation_failed' }, 401: { description: 'missing or wrong X-Admin-Key' }, 404: { description: 'category_not_found' } },
      },
      delete: {
        summary: 'Delete a category that has no dishes',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 204: { description: 'deleted' }, 401: { description: 'missing or wrong X-Admin-Key' }, 404: { description: 'category_not_found' }, 409: { description: 'category_in_use' } },
      },
    },
    '/api/admin/restaurants': {
      get: { summary: 'Restaurants (admin)', security: [{ AdminKey: [] }], responses: { 200: { description: 'ok' }, 401: { description: 'missing or wrong X-Admin-Key' } } },
      post: {
        summary: 'Create a restaurant',
        security: [{ AdminKey: [] }],
        requestBody: { required: true, content: { 'application/json': { example: { id: 'test-kitchen', name: 'Test Kitchen', address: 'Kouba, Algiers', deliveryMinutes: 30, deliveryFeeEgp: 200 } } } },
        responses: { 201: { description: 'created' }, 400: { description: 'validation_failed' }, 401: { description: 'missing or wrong X-Admin-Key' }, 409: { description: 'restaurant_exists' } },
      },
    },
    '/api/admin/restaurants/{id}': {
      patch: {
        summary: 'Change one restaurant',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: { required: true, content: { 'application/json': { example: { deliveryMinutes: 40, isOpen: false } } } },
        responses: { 200: { description: 'ok' }, 400: { description: 'validation_failed' }, 401: { description: 'missing or wrong X-Admin-Key' }, 404: { description: 'restaurant_not_found' } },
      },
      delete: {
        summary: 'Delete a restaurant that has no dishes',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 204: { description: 'deleted' }, 401: { description: 'missing or wrong X-Admin-Key' }, 404: { description: 'restaurant_not_found' }, 409: { description: 'restaurant_in_use' } },
      },
    },
    '/api/admin/offers': {
      get: { summary: 'Offers (admin)', security: [{ AdminKey: [] }], responses: { 200: { description: 'ok' }, 401: { description: 'missing or wrong X-Admin-Key' } } },
      post: {
        summary: 'Create an offer',
        security: [{ AdminKey: [] }],
        requestBody: { required: true, content: { 'application/json': { example: { id: 'offer-tikka', title: 'Tikka week', subtitle: '15% off all grills', dishId: 'grilled-chicken', discountPercent: 15 } } } },
        responses: { 201: { description: 'created' }, 400: { description: 'validation_failed, dish_not_found' }, 401: { description: 'missing or wrong X-Admin-Key' }, 409: { description: 'offer_exists' } },
      },
    },
    '/api/admin/offers/{id}': {
      patch: {
        summary: 'Change one offer',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        requestBody: { required: true, content: { 'application/json': { example: { discountPercent: 20 } } } },
        responses: { 200: { description: 'ok' }, 400: { description: 'validation_failed, dish_not_found' }, 401: { description: 'missing or wrong X-Admin-Key' }, 404: { description: 'offer_not_found' } },
      },
      delete: {
        summary: 'Delete an offer',
        security: [{ AdminKey: [] }],
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 204: { description: 'deleted' }, 401: { description: 'missing or wrong X-Admin-Key' }, 404: { description: 'offer_not_found' } },
      },
    },
  },
  components: {
    securitySchemes: {
      AdminKey: { type: 'apiKey', in: 'header', name: 'X-Admin-Key' },
      BearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' },
    },
    schemas: {
      AdminDish: {
        type: 'object',
        required: ['id', 'name', 'restaurantId', 'categoryId', 'priceEgp'],
        properties: {
          id: { type: 'string', example: 'chicken-tikka' },
          name: { type: 'string', example: 'Chicken Tikka' },
          restaurantId: { type: 'string', example: 'maison-grill' },
          categoryId: { type: 'string', example: 'cat-burger' },
          priceEgp: { type: 'integer', example: 1200 },
          oldPriceEgp: { type: 'integer', nullable: true, example: null },
          rating: { type: 'number', example: 4.6 },
          ratingCount: { type: 'integer', example: 0 },
          description: { type: 'string', example: 'Grilled chicken skewers' },
          image: { type: 'string', example: 'https://madar-food-api.onrender.com/images/dishes/chicken-tikka.jpg' },
          isAvailable: { type: 'boolean', example: true },
          sortOrder: { type: 'integer', example: 18 },
        },
      },
      AdminCategory: {
        type: 'object',
        required: ['id', 'name', 'icon'],
        properties: {
          id: { type: 'string', example: 'cat-sushi' },
          name: { type: 'string', example: 'Sushi' },
          icon: { type: 'string', example: 'noodles' },
          image: { type: 'string', format: 'uri', nullable: true, example: 'https://example.com/category.jpg' },
          description: { type: 'string', maxLength: 400, example: 'Food category description' },
          isActive: { type: 'boolean', default: true },
          sortOrder: { type: 'integer', example: 4 },
        },
      },
      AdminRestaurant: {
        type: 'object',
        required: ['id', 'name', 'address'],
        properties: {
          id: { type: 'string', example: 'test-kitchen' },
          name: { type: 'string', example: 'Test Kitchen' },
          address: { type: 'string', example: 'Kouba, Algiers' },
          rating: { type: 'number', example: 0 },
          ratingCount: { type: 'integer', example: 0 },
          deliveryFeeEgp: { type: 'integer', example: 200 },
          deliveryMinutes: { type: 'integer', example: 30 },
          image: { type: 'string', example: 'https://madar-food-api.onrender.com/images/restaurants/test-kitchen.jpg' },
          isOpen: { type: 'boolean', example: true },
          sortOrder: { type: 'integer', example: 8 },
        },
      },
      AdminOffer: {
        type: 'object',
        required: ['id', 'title', 'subtitle', 'dishId'],
        properties: {
          id: { type: 'string', example: 'offer-tikka' },
          title: { type: 'string', example: 'Tikka week' },
          subtitle: { type: 'string', example: '15% off all grills' },
          dishId: { type: 'string', example: 'grilled-chicken' },
          discountPercent: { type: 'integer', example: 15 },
          image: { type: 'string', example: 'https://madar-food-api.onrender.com/images/offers/offer-tikka.jpg' },
        },
      },
    },
  },
};

module.exports = openapi;
