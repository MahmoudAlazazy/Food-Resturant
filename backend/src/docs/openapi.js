'use strict';

/**
 * OpenAPI description served at /docs.json and rendered at /docs.
 *
 * Three surfaces, one per user type: /api/auth, /api/user and
 * /api/restaurant. There is no admin namespace in this product.
 */
const UNAUTHORIZED = {
  description: 'no session token, or the token is invalid or expired',
  content: {
    'application/json': {
      example: { error: { code: 'token_missing', message: 'Sign in to continue', details: [] } },
    },
  },
};
const VALIDATION = {
  description: 'a field did not pass its rule',
  content: {
    'application/json': {
      example: {
        error: {
          code: 'validation_failed',
          message: 'The request has invalid fields',
          details: [{ field: 'priceEgp', message: 'must be a positive number' }],
        },
      },
    },
  },
};
const NOT_FOUND = { description: 'not found' };
const NO_CONTENT = { description: 'done, nothing to return' };
const OK = { description: 'ok' };
const CREATED = { description: 'created' };

/** A read that needs the caller's own session. */
const mine = (summary, extra = {}) => ({
  summary,
  security: [{ BearerAuth: [] }],
  responses: { 200: OK, 401: UNAUTHORIZED, ...extra },
});
const idParam = { name: 'id', in: 'path', required: true, schema: { type: 'string' } };
const write = (summary, extra = {}) => ({
  summary,
  security: [{ BearerAuth: [] }],
  responses: { 200: OK, 400: VALIDATION, 401: UNAUTHORIZED, 404: NOT_FOUND, ...extra },
});

const openapi = {
  openapi: '3.0.3',
  info: {
    title: 'Madar Food API',
    version: '2.0.0',
    description:
      'The customer app uses /api/auth and /api/user. The POS uses /api/restaurant. ' +
      'Every response wraps its payload in { "data": ... } and every error in { "error": { code, message, details } }.',
  },
  servers: [{ url: '/' }],
  tags: [
    { name: 'Auth', description: 'Signing up, signing in and the signed-in shopper profile' },
    { name: 'User', description: 'What the customer does: browse, cart, orders, addresses, cards' },
    { name: 'Restaurant', description: 'What the merchant does, always inside its own restaurant' },
    { name: 'Uploads', description: 'Product photos' },
    { name: 'Admin', description: 'The platform owner: sign in, stats, merchants, customers' },
  ],
  paths: {
    '/health': { get: { tags: ['Auth'], summary: 'Liveness', responses: { 200: OK } } },

    // ---- Auth
    '/api/auth/register': {
      post: {
        tags: ['Auth'],
        summary: 'Create a shopper account (the phone is optional)',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: { name: 'Amine', email: 'amine@madar.food', password: 'secret123', phone: null },
            },
          },
        },
        responses: { 201: CREATED, 400: VALIDATION, 409: { description: 'email_in_use' } },
      },
    },
    '/api/auth/login': {
      post: {
        tags: ['Auth'],
        summary: 'Sign in',
        requestBody: {
          required: true,
          content: { 'application/json': { example: { email: 'amine@madar.food', password: 'secret123' } } },
        },
        responses: { 200: OK, 401: { description: 'invalid_credentials' } },
      },
    },
    '/api/auth/me': {
      get: { tags: ['Auth'], summary: 'The signed-in shopper', security: [{ BearerAuth: [] }], responses: { 200: OK, 401: UNAUTHORIZED } },
      patch: {
        tags: ['Auth'],
        summary: 'Update name, email or phone',
        security: [{ BearerAuth: [] }],
        requestBody: { required: true, content: { 'application/json': { example: { phone: '01012345678' } } } },
        responses: { 200: OK, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/auth/forgot-password': {
      post: { tags: ['Auth'], summary: 'Send a reset code', responses: { 200: OK } },
    },
    '/api/auth/verify-code': { post: { tags: ['Auth'], summary: 'Check a reset code', responses: { 200: OK, 400: VALIDATION } } },
    '/api/auth/reset-password': { post: { tags: ['Auth'], summary: 'Set a new password', responses: { 200: OK, 400: VALIDATION } } },

    // ---- User
    '/api/admin/auth/login': {
      post: {
        tags: ['Admin'],
        summary: 'The owner signs in',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'password'],
                properties: {
                  email: { type: 'string', example: 'owner@madar.food' },
                  password: { type: 'string', example: 'the owner password' },
                },
              },
            },
          },
        },
        responses: {
          200: { description: '{ data: { token, owner } }' },
          401: { description: 'invalid_credentials' },
          400: VALIDATION,
        },
      },
    },
    '/api/admin/stats': {
      get: {
        tags: ['Admin'],
        summary: 'The whole Overview in one call',
        security: [{ BearerAuth: [] }],
        responses: { 200: { description: 'merchants, customers, orders, reviews, governorates, topMerchants' }, 401: UNAUTHORIZED },
      },
    },
    '/api/admin/merchants': {
      get: {
        tags: ['Admin'],
        summary: 'One page of merchants',
        security: [{ BearerAuth: [] }],
        parameters: [
          { name: 'q', in: 'query', schema: { type: 'string' }, description: 'name, address or phone; Arabic letters are folded' },
          { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
          { name: 'pageSize', in: 'query', schema: { type: 'integer', default: 20, maximum: 100 } },
          { name: 'governorateId', in: 'query', schema: { type: 'string' } },
          { name: 'status', in: 'query', schema: { type: 'string', enum: ['active', 'suspended'] } },
          { name: 'sort', in: 'query', schema: { type: 'string', enum: ['reviews', 'rating', 'newest'], default: 'reviews' } },
        ],
        responses: { 200: { description: '{ data: [...], meta: { page, pageSize, total, totalPages } }' }, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/admin/merchants/{id}': {
      patch: {
        tags: ['Admin'],
        summary: 'Suspend or restore a merchant',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: { type: 'object', required: ['status'], properties: { status: { type: 'string', enum: ['suspended', 'active'] } } },
            },
          },
        },
        responses: { 200: { description: 'the merchant, with status and suspendedAt' }, 400: VALIDATION, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/restaurant/menu/import': {
      post: {
        tags: ['Restaurant'],
        summary: 'Import a whole menu (the paper-menu reader writes here)',
        description:
          'One call writes the whole table the paper-menu reader produced: sections, dishes, prices, sizes and photos. ' +
          'The restaurant always comes from the merchant token, so any restaurantId in the body is ignored and one merchant ' +
          'can never write into another catalogue. Ids are derived from the names, so sending the same menu twice creates ' +
          'nothing the second time and reports it under skipped. Validation is all-or-nothing: one bad row rejects the whole ' +
          'import with a 400 that names the field, and nothing is written. Upload each photo with POST /api/restaurant/uploads ' +
          'first and pass the returned url as image.',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['categories'],
                example: {
                  categories: [
                    {
                      name: 'العصائر',
                      dishes: [
                        {
                          name: 'عصير مانجو',
                          priceEgp: 45,
                          description: 'مانجو بلدي طازج',
                          image: 'https://madar-food-api.onrender.com/api/uploads/u-example.jpg',
                          sizes: [{ label: 'وسط', extraEgp: 0 }, { label: 'كبير', extraEgp: 15 }],
                        },
                      ],
                    },
                  ],
                },
                properties: {
                  categories: {
                    type: 'array',
                    items: {
                      type: 'object',
                      required: ['name', 'dishes'],
                      properties: {
                        name: { type: 'string', example: 'العصائر' },
                        dishes: {
                          type: 'array',
                          items: {
                            type: 'object',
                            required: ['name', 'priceEgp'],
                            properties: {
                              name: { type: 'string', example: 'عصير مانجو' },
                              priceEgp: { type: 'integer', example: 45 },
                              description: { type: 'string' },
                              image: { type: 'string', description: 'a URL returned by POST /api/restaurant/uploads' },
                              sizes: {
                                type: 'array',
                                items: {
                                  type: 'object',
                                  properties: {
                                    label: { type: 'string', example: 'كبير' },
                                    extraEgp: { type: 'integer', example: 10 },
                                  },
                                },
                              },
                            },
                          },
                        },
                      },
                    },
                  },
                },
              },
            },
          },
        },
        responses: {
          201: { description: '{ data: { restaurantId, categoriesCreated, dishesCreated, created, skipped } }' },
          400: VALIDATION,
          401: UNAUTHORIZED,
        },
      },
    },
    '/api/admin/messages': {
      post: {
        tags: ['Admin'],
        summary: 'Send one message to a customer or a merchant',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['recipientType', 'recipientId', 'title', 'body'],
                properties: {
                  recipientType: { type: 'string', enum: ['user', 'merchant'] },
                  recipientId: { type: 'string', example: 'demo-merchant-7' },
                  title: { type: 'string', example: 'تنبيه' },
                  body: { type: 'string', example: 'راجع قائمتك قبل المساء' },
                },
              },
            },
          },
        },
        responses: { 201: { description: 'the stored notification' }, 400: VALIDATION, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/admin/pages': {
      get: {
        tags: ['Admin'],
        summary: 'Every platform page, published or not',
        security: [{ BearerAuth: [] }],
        responses: { 200: { description: '{ data: [ { slug, title, body, published, updatedAt, updatedBy } ] }' }, 401: UNAUTHORIZED },
      },
    },
    '/api/admin/pages/{slug}': {
      get: {
        tags: ['Admin'],
        summary: 'One page for the editor',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        responses: { 200: { description: 'the page' }, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
      put: {
        tags: ['Admin'],
        summary: 'Rewrite a page',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  title: { type: 'string' },
                  body: { type: 'string', description: 'stored exactly as sent' },
                  published: { type: 'boolean' },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'the page as saved' }, 400: VALIDATION, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/admin/customers': {
      get: {
        tags: ['Admin'],
        summary: 'One page of customers with their order counts',
        security: [{ BearerAuth: [] }],
        parameters: [
          { name: 'q', in: 'query', schema: { type: 'string' }, description: 'name, email or phone' },
          { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
          { name: 'pageSize', in: 'query', schema: { type: 'integer', default: 20, maximum: 100 } },
          { name: 'city', in: 'query', schema: { type: 'string' } },
          { name: 'sort', in: 'query', schema: { type: 'string', enum: ['newest', 'orders'], default: 'newest' } },
        ],
        responses: { 200: { description: '{ data: [...], meta: { page, pageSize, total, totalPages } }' }, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/user/home': { get: { tags: ['User'], summary: 'Home feed', responses: { 200: OK } } },
    '/api/user/categories': { get: { tags: ['User'], summary: 'Categories', responses: { 200: OK } } },
    '/api/user/restaurants': {
      get: {
        tags: ['User'],
        summary: 'Restaurants',
        parameters: [
          { name: 'q', in: 'query', schema: { type: 'string' } },
          { name: 'categoryId', in: 'query', schema: { type: 'string' } },
          { name: 'page', in: 'query', schema: { type: 'integer', default: 1, minimum: 1 } },
          { name: 'pageSize', in: 'query', schema: { type: 'integer', default: 20, minimum: 1, maximum: 100 } },
        ],
        responses: {
          200: {
            description: 'one page: { data: [...], meta: { page, pageSize, total, totalPages } }',
          },
        },
      },
    },
    '/api/user/restaurants/{id}': {
      get: { tags: ['User'], summary: 'One restaurant with its menu', parameters: [idParam], responses: { 200: OK, 404: NOT_FOUND } },
    },
    '/api/user/dishes': {
      get: {
        tags: ['User'],
        summary: 'Dishes',
        parameters: [
          { name: 'restaurantId', in: 'query', schema: { type: 'string' } },
          { name: 'categoryId', in: 'query', schema: { type: 'string' } },
          { name: 'q', in: 'query', schema: { type: 'string' } },
          { name: 'page', in: 'query', schema: { type: 'integer', default: 1, minimum: 1 } },
          { name: 'pageSize', in: 'query', schema: { type: 'integer', default: 20, minimum: 1, maximum: 100 } },
        ],
        responses: {
          200: {
            description: 'one page: { data: [...], meta: { page, pageSize, total, totalPages } }',
          },
        },
      },
    },
    '/api/user/dishes/{id}': {
      get: { tags: ['User'], summary: 'One dish', parameters: [idParam], responses: { 200: OK, 404: NOT_FOUND } },
    },
    '/api/user/restaurants/cuisines': {
      get: {
        tags: ['User'],
        summary: 'The cuisines that exist on merchant rows, with a merchant count each',
        responses: { 200: { description: '{ data: [ { cuisine, count } ] }' } },
      },
    },
    '/api/user/dishes/popular': {
      get: {
        tags: ['User'],
        summary: 'Popular dishes, ranked by real orders then restaurant review volume',
        parameters: [
          { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
          { name: 'pageSize', in: 'query', schema: { type: 'integer', default: 20 } },
        ],
        responses: { 200: { description: '{ data: [dish with orderCount and restaurantName], meta }' } },
      },
    },
    '/api/user/notifications': {
      get: {
        tags: ['User'],
        summary: 'The bell: messages the owner sent, with an unread count',
        security: [{ BearerAuth: [] }],
        parameters: [
          { name: 'page', in: 'query', schema: { type: 'integer', default: 1 } },
          { name: 'pageSize', in: 'query', schema: { type: 'integer', default: 20 } },
        ],
        responses: { 200: { description: '{ data: [...], meta: { page, pageSize, total, totalPages, unreadCount } }' }, 401: UNAUTHORIZED },
      },
    },
    '/api/user/notifications/{id}/read': {
      post: {
        tags: ['User'],
        summary: 'Mark one message read',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        responses: { 200: { description: '{ data: { id, readAt } }' }, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/user/notifications/read-all': {
      post: {
        tags: ['User'],
        summary: 'Mark every message read',
        security: [{ BearerAuth: [] }],
        responses: { 200: { description: '{ data: { marked, readAt } }' }, 401: UNAUTHORIZED },
      },
    },
    '/api/user/push/public-key': {
      get: {
        tags: ['User'],
        summary: 'The VAPID public key a browser subscribes with',
        responses: { 200: { description: '{ data: { publicKey } }' } },
      },
    },
    '/api/user/push/subscriptions': {
      post: {
        tags: ['User'],
        summary: 'Register this browser for push',
        security: [{ BearerAuth: [] }],
        responses: { 201: { description: '{ data: { endpoint, registered } }' }, 400: VALIDATION, 401: UNAUTHORIZED },
      },
      delete: {
        tags: ['User'],
        summary: 'Drop a push subscription',
        security: [{ BearerAuth: [] }],
        parameters: [{ name: 'endpoint', in: 'query', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: '{ data: { endpoint, removed } }' }, 401: UNAUTHORIZED },
      },
    },
    '/api/user/pages/{slug}': {
      get: {
        tags: ['User'],
        summary: 'A platform page (privacy-policy, terms, about, refund-policy)',
        parameters: [{ name: 'slug', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: '{ data: { slug, title, body, updatedAt } }' }, 404: NOT_FOUND },
      },
    },
    '/api/user/offers': { get: { tags: ['User'], summary: 'Offers', responses: { 200: OK } } },
    '/api/user/locations': {
      get: { tags: ['User'], summary: 'Governorates and their centres', responses: { 200: OK } },
    },
    '/api/user/cart': {
      get: mine('The cart with prices from the catalog'),
      put: {
        summary: 'Replace the cart',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: { 'application/json': { example: { lines: [{ dishId: 'margherita', size: 'Small', quantity: 2 }] } } },
        },
        responses: { 200: OK, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/user/orders': {
      get: {
        ...mine('Orders of the signed-in shopper'),
        parameters: [{ name: 'status', in: 'query', schema: { type: 'string', enum: ['active', 'past'] } }],
      },
      post: {
        summary: 'Place an order',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: {
                restaurantId: 'pizza-31',
                addressId: 'home',
                paymentMethodId: 'card-1',
                items: [{ dishId: 'margherita', size: 'Small', quantity: 2 }],
              },
            },
          },
        },
        responses: {
          201: CREATED,
          400: { description: 'validation_failed, phone_required, mixed_restaurant_cart' },
          401: UNAUTHORIZED,
        },
      },
    },
    '/api/user/orders/{id}': {
      get: { tags: ['User'], summary: 'One order', security: [{ BearerAuth: [] }], parameters: [idParam], responses: { 200: OK, 401: UNAUTHORIZED, 404: NOT_FOUND } },
    },
    '/api/user/orders/{id}/cancel': {
      post: {
        tags: ['User'],
        summary: 'Cancel an order that has not gone out',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        responses: { 200: OK, 401: UNAUTHORIZED, 404: NOT_FOUND, 409: { description: 'order_not_cancellable' } },
      },
    },
    '/api/user/addresses': {
      get: mine('Saved addresses'),
      post: {
        summary: 'Save an address',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': { example: { label: 'Home', line: '12 El Bahr Street', city: 'Mansoura' } },
          },
        },
        responses: { 201: CREATED, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/user/addresses/{id}': {
      patch: write('Update an address', {}),
      delete: {
        tags: ['User'],
        summary: 'Delete an address',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        responses: { 204: NO_CONTENT, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/user/payment-methods': {
      get: mine('Saved cards'),
      post: {
        summary: 'Save a card',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: { 'application/json': { example: { brand: 'Visa', last4: '4242' } } },
        },
        responses: { 201: CREATED, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/user/payment-methods/{id}': {
      patch: write('Rename a card or make it the default'),
      delete: {
        tags: ['User'],
        summary: 'Delete a card',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        responses: { 204: NO_CONTENT, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },

    // ---- Restaurant
    '/api/restaurant/auth/register': {
      post: {
        tags: ['Restaurant'],
        summary: 'Open a merchant account and its restaurant',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: { restaurantName: 'Test Kitchen', email: 'kitchen@test.local', password: 'test-password-123' },
            },
          },
        },
        responses: { 201: CREATED, 400: VALIDATION, 409: { description: 'email_in_use' } },
      },
    },
    '/api/restaurant/auth/login': {
      post: {
        tags: ['Restaurant'],
        summary: 'Merchant sign-in',
        requestBody: {
          required: true,
          content: { 'application/json': { example: { email: 'kitchen@test.local', password: 'test-password-123' } } },
        },
        responses: { 200: OK, 401: { description: 'invalid_credentials' } },
      },
    },
    '/api/restaurant/auth/me': {
      get: { tags: ['Restaurant'], summary: 'The signed-in merchant account', security: [{ BearerAuth: [] }], responses: { 200: OK, 401: UNAUTHORIZED } },
    },
    '/api/restaurant/profile': {
      get: { tags: ['Restaurant'], summary: 'The merchant account and its restaurant', security: [{ BearerAuth: [] }], responses: { 200: OK, 401: UNAUTHORIZED } },
      patch: {
        tags: ['Restaurant'],
        summary: 'Edit the restaurant name, address, delivery terms or opening state',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: { restaurantName: 'Trattoria Napoli', address: 'El Bahr Street', deliveryFeeEgp: 200, deliveryMinutes: 30, isOpen: true },
            },
          },
        },
        responses: { 200: OK, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/restaurant/categories': {
      get: mine('Categories of the signed-in restaurant'),
      post: {
        summary: 'Create a category',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: { 'application/json': { example: { id: 'cat-sushi', name: 'Sushi', icon: 'noodles' } } },
        },
        responses: { 201: CREATED, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },
    '/api/restaurant/categories/{id}': {
      patch: write('Update a category'),
      delete: {
        tags: ['Restaurant'],
        summary: 'Delete a category',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        responses: { 204: NO_CONTENT, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/restaurant/products': {
      get: mine('Products of the signed-in restaurant'),
      post: {
        summary: 'Create a product',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: { id: 'chicken-tikka', name: 'Chicken Tikka', categoryId: 'cat-burger', priceEgp: 1200 },
            },
          },
        },
        responses: { 201: CREATED, 400: VALIDATION, 401: UNAUTHORIZED, 409: { description: 'dish_exists' } },
      },
    },
    '/api/restaurant/products/{id}': {
      patch: write('Update a product'),
      delete: {
        tags: ['Restaurant'],
        summary: 'Delete a product',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        responses: { 204: NO_CONTENT, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/restaurant/orders': {
      get: {
        ...mine('Orders of the signed-in restaurant'),
        parameters: [
          { name: 'status', in: 'query', schema: { type: 'string' } },
          { name: 'q', in: 'query', schema: { type: 'string' } },
        ],
      },
    },
    '/api/restaurant/orders/{id}': {
      get: { tags: ['Restaurant'], summary: 'One order of the restaurant', security: [{ BearerAuth: [] }], parameters: [idParam], responses: { 200: OK, 401: UNAUTHORIZED, 404: NOT_FOUND } },
    },
    '/api/restaurant/orders/{id}/status': {
      patch: {
        tags: ['Restaurant'],
        summary: 'Move an order along',
        security: [{ BearerAuth: [] }],
        parameters: [idParam],
        requestBody: {
          required: true,
          content: {
            'application/json': { example: { status: 'on_the_way' }, schema: { type: 'object', properties: { status: { type: 'string', enum: ['preparing', 'on_the_way', 'delivered'] } } } },
          },
        },
        responses: { 200: OK, 400: VALIDATION, 401: UNAUTHORIZED, 404: NOT_FOUND },
      },
    },
    '/api/restaurant/stats': {
      get: { tags: ['Restaurant'], summary: 'Counts for the restaurant dashboard', security: [{ BearerAuth: [] }], responses: { 200: OK, 401: UNAUTHORIZED } },
    },
    '/api/restaurant/uploads': {
      post: {
        tags: ['Restaurant'],
        summary: 'Upload a product photo (JPG, PNG or WEBP, up to 5MB)',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'multipart/form-data': {
              schema: { type: 'object', properties: { file: { type: 'string', format: 'binary' } } },
            },
          },
        },
        responses: { 201: CREATED, 400: VALIDATION, 401: UNAUTHORIZED },
      },
    },

    '/api/restaurant/menu/extract': {
      post: {
        tags: ['Restaurant'],
        summary: 'Read photographed menu pages into a draft table',
        description:
          'Send one to six photos of a paper menu as multipart field `pages`. Each page is read into sections, dishes, ' +
          'prices and sizes, and every dish that has a picture printed on the page gets that picture cropped out and stored, ' +
          'with its url returned as `image`. Nothing is written to the catalogue: the merchant corrects the draft and sends ' +
          'it to POST /api/restaurant/menu/import. Every page comes back in `pages` with a status: `read`, `empty`, or ' +
          '`unreadable` with the reason (glare, blur, cut off), and an unreadable page contributes no rows at all. A field ' +
          'the reader was unsure of is listed in that dish\'s `uncertain` and its confidence is returned, so the review ' +
          'screen can ask for it instead of guessing. Prices are parsed from Arabic-Indic digits and currency words into ' +
          'whole EGP; a price it cannot read is null, never invented. `usage` reports the tokens and the cost in USD.',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'multipart/form-data': {
              schema: {
                type: 'object',
                properties: {
                  pages: { type: 'array', items: { type: 'string', format: 'binary' } },
                },
              },
            },
          },
        },
        responses: {
          200: OK,
          400: VALIDATION,
          401: UNAUTHORIZED,
          502: { description: 'vision_failed, vision_timeout, vision_empty' },
          503: { description: 'vision_not_configured' },
        },
      },
    },

    '/api/restaurant/menu/photo': {
      post: {
        tags: ['Restaurant'],
        summary: 'Crop one dish photo out of an uploaded menu page',
        description:
          'The paper-menu reader detects a dish picture on a page the merchant uploaded, and this turns that region into a ' +
          'real photo. `box` is the region as a fraction of the page (0 to 1 on each axis), which is resolution independent, ' +
          'so the same box works for a phone photo or a scan. The page itself is left untouched: the crop is stored as its ' +
          'own upload and its url is what you pass as `image` to POST /api/restaurant/menu/import. A region that is off the ' +
          'page, too small to use, or a long thin line of text is refused with 400 (crop_outside_page, crop_too_small, ' +
          'crop_aspect) rather than stretched into a blurry photo, so mark that dish as having no photo instead.',
        security: [{ BearerAuth: [] }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              example: { uploadId: 'u-m4x1k9-a8f3qd', box: { x: 0.22, y: 0.24, width: 0.36, height: 0.3 } },
            },
          },
        },
        responses: {
          201: CREATED,
          400: VALIDATION,
          401: UNAUTHORIZED,
          404: { description: 'upload_not_found' },
        },
      },
    },

    // ---- Uploads
    '/api/uploads/{file}': {
      get: {
        tags: ['Uploads'],
        summary: 'Serve an uploaded photo',
        parameters: [{ name: 'file', in: 'path', required: true, schema: { type: 'string' } }],
        responses: { 200: { description: 'the image bytes' }, 404: NOT_FOUND },
      },
    },
  },
  components: {
    securitySchemes: { BearerAuth: { type: 'http', scheme: 'bearer', bearerFormat: 'JWT' } },
    schemas: {
      Product: {
        type: 'object',
        required: ['id', 'name', 'restaurantId', 'categoryId', 'priceEgp'],
        properties: {
          id: { type: 'string', example: 'chicken-tikka' },
          name: { type: 'string', example: 'Chicken Tikka' },
          restaurantId: { type: 'string', example: 'maison-grill' },
          categoryId: { type: 'string', example: 'cat-burger' },
          priceEgp: { type: 'integer', example: 1200 },
          oldPriceEgp: { type: 'integer', nullable: true, example: null },
          // A dish has no reviews of its own, so it has no rating.
          rating: { type: 'number', nullable: true, example: null, description: 'Always null: nothing reviews a dish on its own. Read restaurantRating for the kitchen.' },
          ratingCount: { type: 'integer', example: 0, description: 'Always 0, for the same reason.' },
          description: { type: 'string', example: 'Grilled chicken skewers' },
          image: { type: 'string', example: 'https://madar-food-api.onrender.com/images/dishes/chicken-tikka.jpg' },
          isAvailable: { type: 'boolean', example: true },
          sortOrder: { type: 'integer', example: 18 },
        },
      },
      Category: {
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
      Restaurant: {
        type: 'object',
        required: ['id', 'name', 'address'],
        properties: {
          id: { type: 'string', example: 'test-kitchen' },
          name: { type: 'string', example: 'Test Kitchen' },
          address: { type: 'string', example: 'Kouba, Algiers' },
          rating: { type: 'number', nullable: true, example: 4.5, description: 'The average of the restaurant reviews, one decimal. Null when there are none: no reviews means no rating, never zero stars.' },
          ratingCount: { type: 'integer', example: 14, description: 'The number of reviews. Same number as reviewCount.' },
          reviewCount: { type: 'integer', example: 14, description: 'The number of reviews.' },
          deliveryFeeEgp: { type: 'integer', example: 200 },
          deliveryMinutes: { type: 'integer', example: 30 },
          image: { type: 'string', example: 'https://madar-food-api.onrender.com/images/restaurants/test-kitchen.jpg' },
          isOpen: { type: 'boolean', example: true },
        },
      },
      Order: {
        type: 'object',
        required: ['id', 'status', 'items'],
        properties: {
          id: { type: 'string', example: 'order-1833' },
          restaurantId: { type: 'string', example: 'pizza-31' },
          status: { type: 'string', enum: ['preparing', 'on_the_way', 'delivered', 'cancelled'] },
          placedAt: { type: 'string', format: 'date-time' },
          items: {
            type: 'array',
            items: {
              type: 'object',
              properties: {
                dishId: { type: 'string' },
                name: { type: 'string' },
                size: { type: 'string' },
                quantity: { type: 'integer' },
                unitPriceEgp: { type: 'integer' },
              },
            },
          },
          subtotalEgp: { type: 'integer' },
          deliveryFeeEgp: { type: 'integer' },
          totalEgp: { type: 'integer' },
        },
      },
    },
  },
};

module.exports = openapi;
