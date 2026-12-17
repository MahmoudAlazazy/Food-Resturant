-- 004_notifications: messages from the owner, and the push subscriptions that
-- carry them to a closed app.
--
-- A notification is stored first and pushed second. The in-app bell reads the
-- table, so a push that fails changes nothing about what the recipient sees.

create table if not exists notifications (
  id text primary key,
  recipient_type text not null check (recipient_type in ('user', 'merchant')),
  recipient_id text not null,
  title text not null,
  body text not null,
  sent_by text not null default 'owner',
  sent_at timestamptz not null default now(),
  read_at timestamptz,
  delivered_push_at timestamptz,
  data jsonb not null
);

create index if not exists notifications_recipient_idx
  on notifications (recipient_type, recipient_id, sent_at desc);

create table if not exists push_subscriptions (
  id text primary key,
  recipient_type text not null check (recipient_type in ('user', 'merchant')),
  recipient_id text not null,
  endpoint text not null,
  p256dh text not null,
  auth text not null,
  user_agent text not null default '',
  created_at timestamptz not null default now(),
  data jsonb not null
);

-- One row per browser: the same endpoint registered twice is the same device.
create unique index if not exists push_subscriptions_endpoint
  on push_subscriptions (endpoint);
create index if not exists push_subscriptions_recipient_idx
  on push_subscriptions (recipient_type, recipient_id);
