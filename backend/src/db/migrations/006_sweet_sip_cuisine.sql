-- 006_sweet_sip_cuisine: a shop's tag says what it mostly sells.
--
-- Sweet & Sip is a dessert-and-drinks cafe: ten of its fifteen dishes are
-- drinks (four juices, four coffees and teas, two cold drinks) and five are
-- desserts. The app shows one cuisine per shop, and the merchant seed now
-- names Juices, which is the line most of its menu belongs to. This brings a
-- database that was seeded before that change in line with it.
--
-- The row is found by the merchant's login, never by a positional id, and a
-- database without that merchant (or with a cuisine somebody chose by hand) is
-- left exactly as it is.

update restaurants r
   set data = jsonb_set(r.data, '{cuisine}', to_jsonb('Juices'::text), true)
  from restaurant_accounts a
 where a.restaurant_id = r.id
   and a.email = 'sweetsip@madar.test'
   and r.data->>'cuisine' = 'Desserts';
