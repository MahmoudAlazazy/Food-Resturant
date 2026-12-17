-- 002_reviews: one rating per customer per restaurant.
--
-- The average and the count live on the restaurant row itself (rating,
-- ratingCount), because every catalog response carries them and recomputing an
-- average over every review on each list request would be wasteful.

create table if not exists reviews (
  id text primary key,
  restaurant_id text not null,
  user_id text not null references users (id) on delete cascade,
  rating integer not null check (rating between 1 and 5),
  comment text not null default '',
  position bigint not null,
  created_at timestamptz not null default now(),
  data jsonb not null
);

-- One review per customer per restaurant.
create unique index if not exists reviews_one_per_customer
  on reviews (restaurant_id, user_id);
create index if not exists reviews_restaurant_idx on reviews (restaurant_id);
