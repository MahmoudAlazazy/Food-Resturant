-- 001_init: the Madar Food API data model.
--
-- One table per entity the API serves. Identity, the columns the API filters or
-- joins on, and `position` (the order the store hands rows back in) are real
-- columns; the full record lives in `data jsonb`, so a row read back out of the
-- database is the exact object the in-memory store used to hold and no response
-- body changes shape.

create table if not exists categories (
  id text primary key,
  restaurant_id text,
  name text not null default '',
  position bigint not null,
  data jsonb not null
);
create index if not exists categories_restaurant_idx on categories (restaurant_id);

create table if not exists restaurants (
  id text primary key,
  name text not null default '',
  position bigint not null,
  data jsonb not null
);

create table if not exists dishes (
  id text primary key,
  restaurant_id text,
  category_id text,
  name text not null default '',
  price_egp numeric,
  position bigint not null,
  data jsonb not null
);
create index if not exists dishes_restaurant_idx on dishes (restaurant_id);
create index if not exists dishes_category_idx on dishes (category_id);

create table if not exists offers (
  id text primary key,
  dish_id text,
  position bigint not null,
  data jsonb not null
);

create table if not exists governorates (
  id text primary key,
  position bigint not null,
  data jsonb not null
);

create table if not exists centers (
  id text primary key,
  governorate_id text,
  position bigint not null,
  data jsonb not null
);
create index if not exists centers_governorate_idx on centers (governorate_id);

-- Accounts that sign in from the app. `data` holds the login record; the
-- profile the app reads lives in `accounts` because the two are updated by
-- different endpoints.
create table if not exists users (
  id text primary key,
  email text not null unique,
  phone text,
  position bigint not null,
  data jsonb not null,
  created_at timestamptz not null default now()
);

create table if not exists accounts (
  user_id text primary key references users (id) on delete cascade,
  profile jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists addresses (
  user_id text not null references users (id) on delete cascade,
  id text not null,
  position bigint not null,
  data jsonb not null,
  primary key (user_id, id)
);

create table if not exists payment_methods (
  user_id text not null references users (id) on delete cascade,
  id text not null,
  position bigint not null,
  data jsonb not null,
  primary key (user_id, id)
);

create table if not exists cart_items (
  user_id text not null references users (id) on delete cascade,
  position integer not null,
  data jsonb not null,
  primary key (user_id, position)
);

create table if not exists orders (
  id text primary key,
  user_id text not null references users (id) on delete cascade,
  restaurant_id text,
  status text,
  position bigint not null,
  placed_at timestamptz,
  data jsonb not null
);
create index if not exists orders_user_idx on orders (user_id);

-- Merchant logins. Only the password hash is ever stored.
create table if not exists restaurant_accounts (
  id text primary key,
  email text not null unique,
  restaurant_id text,
  position bigint not null,
  data jsonb not null
);

-- Product photos. Render's free filesystem is wiped on every deploy, so the
-- bytes live here and the same /api/uploads/:file URL keeps serving them.
create table if not exists uploads (
  id text primary key,
  name text not null,
  mime_type text not null,
  byte_size integer not null,
  body bytea not null,
  created_at timestamptz not null default now()
);

-- The id counters the repositories used to keep in memory.
create table if not exists counters (
  key text primary key,
  value bigint not null
);
