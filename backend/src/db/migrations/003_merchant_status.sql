-- 003_merchant_status: a merchant can be suspended by the platform.
--
-- Suspension is the platform's switch and is separate from isOpen, which is the
-- merchant's own. It lives in its own column, not in the JSON blob: a
-- suspension that a deploy could silently drop would be worse than no button.
--
-- created_at is added nullable on purpose. Backfilling every existing row with
-- now() would make all 712 merchants look like they signed up this month, so a
-- row gets a real date only when one is known (from its login account).

alter table restaurants add column if not exists status text not null default 'active';
alter table restaurants add column if not exists suspended_at timestamptz;
alter table restaurants add column if not exists created_at timestamptz;

update restaurants r
   set created_at = nullif(a.data->>'createdAt', '')::timestamptz
  from restaurant_accounts a
 where a.restaurant_id = r.id
   and r.created_at is null
   and a.data->>'createdAt' is not null;

create index if not exists restaurants_status_idx on restaurants (status);
create index if not exists restaurants_created_at_idx on restaurants (created_at);
