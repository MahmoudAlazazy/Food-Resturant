'use strict';

const db = require('./pool');

/**
 * Write-through persistence.
 *
 * The repositories are synchronous and keep serving reads from the in-memory
 * store; every mutation hands its row to this module, which queues the SQL and
 * applies it in order on the pool. `flush()` waits for the queue to empty, and
 * the API awaits it before answering a write, so a response is only sent once
 * the change is committed. With no DATABASE_URL the queue is disabled and the
 * API runs exactly as before, which is how the tests run.
 *
 * One API instance owns the store (Render runs a single free instance), so the
 * in-memory copy is the ordering authority and the database is the durable one.
 */
const queue = [];
let draining = false;
let lastError = null;

function enqueue(task) {
  if (!db.enabled) return;
  queue.push(task);
  void drain();
}

async function drain() {
  if (draining) return;
  draining = true;
  try {
    while (queue.length > 0) {
      const task = queue.shift();
      try {
        await task(db.pool);
      } catch (error) {
        lastError = error;
        // eslint-disable-next-line no-console
        console.error('[db] write failed:', error.message);
      }
    }
  } finally {
    draining = false;
  }
}

/** Resolves once every queued write has been applied; throws if one failed. */
async function flush() {
  for (;;) {
    if (!draining && queue.length === 0) break;
    await new Promise((resolve) => setTimeout(resolve, 5));
  }
  if (lastError) {
    const error = lastError;
    lastError = null;
    throw error;
  }
}

const json = (value) => JSON.stringify(value ?? null);

/** `first` matches the store's unshift, `last` its push. */
const position = (table, place, scopeColumn, scopeValue) => {
  const where = scopeColumn ? ` where ${scopeColumn} = $1` : '';
  const params = scopeColumn ? [scopeValue] : [];
  const fn = place === 'last' ? 'max' : 'min';
  const empty = place === 'last' ? -1 : 0;
  const offset = place === 'last' ? 1 : -1;
  return {
    sql: `coalesce((select ${fn}(position) from ${table}${where}), ${empty}) ${offset > 0 ? '+' : '-'} 1`,
    params,
  };
};

function saveCategory(category, place = 'first') {
  const spot = position('categories', place);
  enqueue((pool) =>
    pool.query(
      `insert into categories (id, restaurant_id, name, position, data)
       values ($1, $2, $3, ${spot.sql}, $4::jsonb)
       on conflict (id) do update
         set restaurant_id = excluded.restaurant_id,
             name = excluded.name,
             data = excluded.data`,
      [category.id, category.restaurantId ?? null, category.name ?? '', json(category)],
    ),
  );
}

function deleteCategory(id) {
  enqueue((pool) => pool.query('delete from categories where id = $1', [id]));
}

function saveRestaurant(restaurant, place = 'first') {
  const spot = position('restaurants', place);
  enqueue((pool) =>
    pool.query(
      `insert into restaurants (id, name, position, data, status, suspended_at, created_at)
       values ($1, $2, ${spot.sql}, $3::jsonb, $4, $5, $6)
       on conflict (id) do update
         set name = excluded.name,
             data = excluded.data,
             status = excluded.status,
             suspended_at = excluded.suspended_at,
             created_at = coalesce(restaurants.created_at, excluded.created_at)`,
      [
        restaurant.id,
        restaurant.name ?? '',
        json(restaurant),
        restaurant.status ?? 'active',
        restaurant.suspendedAt ?? null,
        restaurant.createdAt ?? null,
      ],
    ),
  );
}

function deleteRestaurant(id) {
  enqueue((pool) => pool.query('delete from restaurants where id = $1', [id]));
}

function saveDish(dish, place = 'first') {
  const spot = position('dishes', place);
  enqueue((pool) =>
    pool.query(
      `insert into dishes (id, restaurant_id, category_id, name, price_egp, position, data)
       values ($1, $2, $3, $4, $5, ${spot.sql}, $6::jsonb)
       on conflict (id) do update
         set restaurant_id = excluded.restaurant_id,
             category_id = excluded.category_id,
             name = excluded.name,
             price_egp = excluded.price_egp,
             data = excluded.data`,
      [
        dish.id,
        dish.restaurantId ?? null,
        dish.categoryId ?? null,
        dish.name ?? '',
        Number.isFinite(Number(dish.priceEgp)) ? Number(dish.priceEgp) : null,
        json(dish),
      ],
    ),
  );
}

function deleteDish(id) {
  enqueue((pool) => pool.query('delete from dishes where id = $1', [id]));
}

function saveOffer(offer, place = 'first') {
  const spot = position('offers', place);
  enqueue((pool) =>
    pool.query(
      `insert into offers (id, dish_id, position, data)
       values ($1, $2, ${spot.sql}, $3::jsonb)
       on conflict (id) do update
         set dish_id = excluded.dish_id,
             data = excluded.data`,
      [offer.id, offer.dishId ?? null, json(offer)],
    ),
  );
}

function deleteOffer(id) {
  enqueue((pool) => pool.query('delete from offers where id = $1', [id]));
}

function saveGovernorate(row, place = 'last') {
  const spot = position('governorates', place);
  enqueue((pool) =>
    pool.query(
      `insert into governorates (id, position, data)
       values ($1, ${spot.sql}, $2::jsonb)
       on conflict (id) do update set data = excluded.data`,
      [row.id, json(row)],
    ),
  );
}

function deleteGovernorate(id) {
  enqueue(async (pool) => {
    const client = await pool.connect();
    try {
      await client.query('begin');
      await client.query('delete from centers where governorate_id = $1', [id]);
      await client.query('delete from governorates where id = $1', [id]);
      await client.query('commit');
    } catch (error) {
      await client.query('rollback');
      throw error;
    } finally {
      client.release();
    }
  });
}

function saveCenter(row, place = 'last') {
  const spot = position('centers', place);
  enqueue((pool) =>
    pool.query(
      `insert into centers (id, governorate_id, position, data)
       values ($1, $2, ${spot.sql}, $3::jsonb)
       on conflict (id) do update
         set governorate_id = excluded.governorate_id,
             data = excluded.data`,
      [row.id, row.governorateId ?? null, json(row)],
    ),
  );
}

function deleteCenter(id) {
  enqueue((pool) => pool.query('delete from centers where id = $1', [id]));
}

function saveUser(user) {
  const spot = position('users', 'last');
  enqueue((pool) =>
    pool.query(
      `insert into users (id, email, phone, position, data)
       values ($1, $2, $3, ${spot.sql}, $4::jsonb)
       on conflict (id) do update
         set email = excluded.email,
             phone = excluded.phone,
             data = excluded.data`,
      [user.id, String(user.email ?? '').toLowerCase(), user.phone ?? null, json(user)],
    ),
  );
}

function saveAccount(userId, profile) {
  enqueue((pool) =>
    pool.query(
      `insert into accounts (user_id, profile, updated_at)
       values ($1, $2::jsonb, now())
       on conflict (user_id) do update
         set profile = excluded.profile,
             updated_at = now()`,
      [userId, json(profile)],
    ),
  );
}

function saveAddress(userId, address) {
  enqueue((pool) =>
    pool.query(
      `insert into addresses (user_id, id, position, data)
       values ($1, $2, coalesce((select max(position) from addresses where user_id = $1), -1) + 1, $3::jsonb)
       on conflict (user_id, id) do update set data = excluded.data`,
      [userId, address.id, json(address)],
    ),
  );
}

function deleteAddress(userId, id) {
  enqueue((pool) =>
    pool.query('delete from addresses where user_id = $1 and id = $2', [userId, id]),
  );
}

function savePaymentMethod(userId, method) {
  enqueue((pool) =>
    pool.query(
      `insert into payment_methods (user_id, id, position, data)
       values ($1, $2, coalesce((select max(position) from payment_methods where user_id = $1), -1) + 1, $3::jsonb)
       on conflict (user_id, id) do update set data = excluded.data`,
      [userId, method.id, json(method)],
    ),
  );
}

function deletePaymentMethod(userId, id) {
  enqueue((pool) =>
    pool.query('delete from payment_methods where user_id = $1 and id = $2', [userId, id]),
  );
}

function saveOrder(userId, order) {
  enqueue((pool) =>
    pool.query(
      `insert into orders (id, user_id, restaurant_id, status, position, placed_at, data)
       values ($1, $2, $3, $4, coalesce((select min(position) from orders where user_id = $2), 0) - 1, $5::timestamptz, $6::jsonb)
       on conflict (id) do update
         set user_id = excluded.user_id,
             restaurant_id = excluded.restaurant_id,
             status = excluded.status,
             placed_at = excluded.placed_at,
             data = excluded.data`,
      [
        order.id,
        userId,
        order.restaurantId ?? null,
        order.status ?? null,
        order.placedAt ?? null,
        json(order),
      ],
    ),
  );
}

function saveCart(userId, lines) {
  const snapshot = lines.map((line) => ({ ...line }));
  enqueue(async (pool) => {
    const client = await pool.connect();
    try {
      await client.query('begin');
      await client.query('delete from cart_items where user_id = $1', [userId]);
      for (const [index, line] of snapshot.entries()) {
        await client.query(
          'insert into cart_items (user_id, position, data) values ($1, $2, $3::jsonb)',
          [userId, index, json(line)],
        );
      }
      await client.query('commit');
    } catch (error) {
      await client.query('rollback');
      throw error;
    } finally {
      client.release();
    }
  });
}

function saveRestaurantAccount(account) {
  const spot = position('restaurant_accounts', 'last');
  enqueue((pool) =>
    pool.query(
      `insert into restaurant_accounts (id, email, restaurant_id, position, data)
       values ($1, $2, $3, ${spot.sql}, $4::jsonb)
       on conflict (id) do update
         set email = excluded.email,
             restaurant_id = excluded.restaurant_id,
             data = excluded.data`,
      [account.id, String(account.email ?? '').toLowerCase(), account.restaurantId ?? null, json(account)],
    ),
  );
}

function saveReview(review) {
  enqueue((pool) =>
    pool.query(
      `insert into reviews (id, restaurant_id, user_id, rating, comment, position, created_at, data)
       values ($1, $2, $3, $4, $5, coalesce((select max(position) from reviews), -1) + 1, $6::timestamptz, $7::jsonb)
       on conflict (id) do update
         set rating = excluded.rating,
             comment = excluded.comment,
             data = excluded.data`,
      [
        review.id,
        review.restaurantId,
        review.userId,
        Number(review.rating),
        review.comment ?? '',
        review.createdAt ?? null,
        json(review),
      ],
    ),
  );
}

function savePage(page) {
  enqueue((pool) =>
    pool.query(
      `insert into pages (slug, title, body, published, updated_at, updated_by, data)
       values ($1, $2, $3, $4, $5::timestamptz, $6, $7::jsonb)
       on conflict (slug) do update
         set title = excluded.title,
             body = excluded.body,
             published = excluded.published,
             updated_at = excluded.updated_at,
             updated_by = excluded.updated_by,
             data = excluded.data`,
      [
        page.slug,
        page.title,
        page.body,
        page.published !== false,
        page.updatedAt ?? new Date().toISOString(),
        page.updatedBy ?? 'owner',
        json(page),
      ],
    ),
  );
}

function saveNotification(notification) {
  enqueue((pool) =>
    pool.query(
      `insert into notifications
         (id, recipient_type, recipient_id, title, body, sent_by, sent_at, read_at, delivered_push_at, data)
       values ($1, $2, $3, $4, $5, $6, $7::timestamptz, $8::timestamptz, $9::timestamptz, $10::jsonb)
       on conflict (id) do update
         set read_at = excluded.read_at,
             delivered_push_at = excluded.delivered_push_at,
             data = excluded.data`,
      [
        notification.id,
        notification.recipientType,
        notification.recipientId,
        notification.title,
        notification.body,
        notification.sentBy ?? 'owner',
        notification.sentAt ?? new Date().toISOString(),
        notification.readAt ?? null,
        notification.deliveredPushAt ?? null,
        json(notification),
      ],
    ),
  );
}

function savePushSubscription(subscription) {
  enqueue((pool) =>
    pool.query(
      `insert into push_subscriptions
         (id, recipient_type, recipient_id, endpoint, p256dh, auth, user_agent, created_at, data)
       values ($1, $2, $3, $4, $5, $6, $7, $8::timestamptz, $9::jsonb)
       on conflict (endpoint) do update
         set recipient_type = excluded.recipient_type,
             recipient_id = excluded.recipient_id,
             p256dh = excluded.p256dh,
             auth = excluded.auth,
             user_agent = excluded.user_agent,
             data = excluded.data`,
      [
        subscription.id,
        subscription.recipientType,
        subscription.recipientId,
        subscription.endpoint,
        subscription.p256dh,
        subscription.auth,
        subscription.userAgent ?? '',
        subscription.createdAt ?? new Date().toISOString(),
        json(subscription),
      ],
    ),
  );
}

function deletePushSubscription(endpoint) {
  enqueue((pool) => pool.query('delete from push_subscriptions where endpoint = $1', [endpoint]));
}

function saveUpload(id, stored) {
  enqueue((pool) =>
    pool.query(
      `insert into uploads (id, name, mime_type, byte_size, body)
       values ($1, $2, $3, $4, $5)
       on conflict (id) do update
         set name = excluded.name,
             mime_type = excluded.mime_type,
             byte_size = excluded.byte_size,
             body = excluded.body`,
      [id, stored.name, stored.type, stored.body.length, stored.body],
    ),
  );
}

function saveCounter(key, value) {
  enqueue((pool) =>
    pool.query(
      `insert into counters (key, value) values ($1, $2)
       on conflict (key) do update set value = excluded.value`,
      [key, value],
    ),
  );
}

/**
 * Writes the whole in-memory seed to the database in one transaction, replacing
 * whatever was there. Used by `npm run seed` and on a first boot of an empty
 * database, so the generated catalog exists in Postgres exactly once.
 */
function writeSeed(store) {
  const snapshot = JSON.parse(
    JSON.stringify({
      categories: store.categories,
      restaurants: store.restaurants,
      dishes: store.dishes,
      offers: store.offers,
      governorates: store.governorates,
      centers: store.centers,
      users: store.users,
      accounts: store.accounts,
      restaurantAccounts: store.restaurantAccounts,
      counters: {
        nextUserId: store.nextUserId,
        nextRestaurantId: store.nextRestaurantId,
        nextRestaurantAccountId: store.nextRestaurantAccountId,
      },
    }),
  );

  enqueue(async (pool) => {
    const client = await pool.connect();
    try {
      await client.query('begin');
      await client.query(`truncate
        reviews, cart_items, addresses, payment_methods, orders, accounts, users,
        categories, dishes, offers, restaurants, governorates, centers,
        restaurant_accounts, counters`);
      for (const [index, row] of snapshot.governorates.entries()) {
        await client.query('insert into governorates (id, position, data) values ($1, $2, $3::jsonb)', [
          row.id,
          index,
          JSON.stringify(row),
        ]);
      }
      for (const [index, row] of snapshot.centers.entries()) {
        await client.query(
          'insert into centers (id, governorate_id, position, data) values ($1, $2, $3, $4::jsonb)',
          [row.id, row.governorateId ?? null, index, JSON.stringify(row)],
        );
      }
      for (const [index, row] of snapshot.categories.entries()) {
        await client.query(
          'insert into categories (id, restaurant_id, name, position, data) values ($1, $2, $3, $4, $5::jsonb)',
          [row.id, row.restaurantId ?? null, row.name ?? '', index, JSON.stringify(row)],
        );
      }
      for (const [index, row] of snapshot.restaurants.entries()) {
        await client.query(
          'insert into restaurants (id, name, position, data) values ($1, $2, $3, $4::jsonb)',
          [row.id, row.name ?? '', index, JSON.stringify(row)],
        );
      }
      for (const [index, row] of snapshot.dishes.entries()) {
        await client.query(
          `insert into dishes (id, restaurant_id, category_id, name, price_egp, position, data)
           values ($1, $2, $3, $4, $5, $6, $7::jsonb)`,
          [
            row.id,
            row.restaurantId ?? null,
            row.categoryId ?? null,
            row.name ?? '',
            Number.isFinite(Number(row.priceEgp)) ? Number(row.priceEgp) : null,
            index,
            JSON.stringify(row),
          ],
        );
      }
      for (const [index, row] of snapshot.offers.entries()) {
        await client.query(
          'insert into offers (id, dish_id, position, data) values ($1, $2, $3, $4::jsonb)',
          [row.id, row.dishId ?? null, index, JSON.stringify(row)],
        );
      }
      for (const [index, user] of snapshot.users.entries()) {
        await client.query(
          'insert into users (id, email, phone, position, data) values ($1, $2, $3, $4, $5::jsonb)',
          [
            user.id,
            String(user.email ?? '').toLowerCase(),
            user.phone ?? null,
            index,
            JSON.stringify(user),
          ],
        );
        const account = snapshot.accounts[user.id];
        if (!account) continue;
        await client.query('insert into accounts (user_id, profile) values ($1, $2::jsonb)', [
          user.id,
          JSON.stringify(account.profile),
        ]);
        for (const [position, address] of (account.addresses ?? []).entries()) {
          await client.query(
            'insert into addresses (user_id, id, position, data) values ($1, $2, $3, $4::jsonb)',
            [user.id, address.id, position, JSON.stringify(address)],
          );
        }
        for (const [position, method] of (account.paymentMethods ?? []).entries()) {
          await client.query(
            'insert into payment_methods (user_id, id, position, data) values ($1, $2, $3, $4::jsonb)',
            [user.id, method.id, position, JSON.stringify(method)],
          );
        }
        for (const [position, line] of (account.cart ?? []).entries()) {
          await client.query(
            'insert into cart_items (user_id, position, data) values ($1, $2, $3::jsonb)',
            [user.id, position, JSON.stringify(line)],
          );
        }
        for (const [position, order] of (account.orders ?? []).entries()) {
          await client.query(
            `insert into orders (id, user_id, restaurant_id, status, position, placed_at, data)
             values ($1, $2, $3, $4, $5, $6::timestamptz, $7::jsonb)`,
            [
              order.id,
              user.id,
              order.restaurantId ?? null,
              order.status ?? null,
              position,
              order.placedAt ?? null,
              JSON.stringify(order),
            ],
          );
        }
      }
      for (const [index, account] of snapshot.restaurantAccounts.entries()) {
        await client.query(
          `insert into restaurant_accounts (id, email, restaurant_id, position, data)
           values ($1, $2, $3, $4, $5::jsonb)`,
          [
            account.id,
            String(account.email ?? '').toLowerCase(),
            account.restaurantId ?? null,
            index,
            JSON.stringify(account),
          ],
        );
      }
      for (const [key, value] of Object.entries(snapshot.counters)) {
        await client.query('insert into counters (key, value) values ($1, $2)', [key, value]);
      }
      await client.query('commit');
    } catch (error) {
      await client.query('rollback');
      throw error;
    } finally {
      client.release();
    }
  });
}

module.exports = {
  enqueue,
  flush,
  saveCategory,
  deleteCategory,
  saveRestaurant,
  deleteRestaurant,
  saveDish,
  deleteDish,
  saveOffer,
  deleteOffer,
  saveGovernorate,
  deleteGovernorate,
  saveCenter,
  deleteCenter,
  saveUser,
  saveAccount,
  saveAddress,
  deleteAddress,
  savePaymentMethod,
  deletePaymentMethod,
  saveOrder,
  saveCart,
  saveRestaurantAccount,
  saveReview,
  savePage,
  saveNotification,
  savePushSubscription,
  deletePushSubscription,
  saveUpload,
  saveCounter,
  writeSeed,
};
