-- 007_menu_photos: no menu shows the same photograph twice.
--
-- The demo data picked a picture at random for each dish, so a shop's menu
-- could show one photo under two dishes (Sweet & Sip showed the same glass for
-- its iced latte and its orange juice). Pictures are handed out again in menu
-- order, per restaurant and per food kind: the first dish of a kind takes the
-- first picture of that kind, the next takes the next one, so a photograph can
-- only repeat inside one menu once that kind's pool is used up.
--
-- A dish whose picture is not a pool photo (a merchant's own upload) is left
-- alone. Nothing but dishes.data.image is touched, and the same rule run twice
-- writes the same rows.

with pool(dir, files) as (
  values
    ('pizza', array['photo-1.jpg', 'photo-2.jpg', 'photo-3.jpg', 'photo-4.jpg', 'photo-5.jpg', 'photo-6.jpg', 'photo-7.jpg', 'photo-8.jpg', 'photo-9.jpg', 'photo-10.jpg']),
    ('grill', array['commons-1.jpg', 'commons-2.jpg', 'commons-3.jpg', 'commons-4.jpg', 'commons-5.jpg', 'commons-6.jpg', 'commons-7.jpg', 'commons-8.jpg', 'commons-9.jpg', 'commons-10.jpg', 'repo-1.jpg', 'repo-2.jpg', 'repo-3.jpg', 'repo-4.jpg', 'repo-5.jpg', 'repo-6.jpg', 'repo-7.jpg', 'repo-8.jpg']),
    ('shawarma', array['commons-1.jpg', 'commons-2.jpg', 'commons-3.jpg', 'commons-4.jpg', 'commons-5.jpg', 'commons-6.jpg', 'commons-7.jpg', 'commons-8.jpg', 'commons-9.jpg', 'commons-10.jpg', 'repo-1.jpg', 'repo-2.jpg', 'repo-3.jpg', 'repo-4.jpg', 'repo-5.jpg']),
    ('burger', array['commons-1.jpg', 'commons-2.jpg', 'commons-3.jpg', 'commons-4.jpg', 'commons-5.jpg', 'commons-6.jpg', 'commons-7.jpg', 'commons-8.jpg', 'commons-9.jpg', 'commons-10.jpg', 'repo-1.jpg', 'repo-2.jpg']),
    ('pasta', array['commons-1.jpg', 'commons-2.jpg', 'commons-3.jpg', 'commons-4.jpg', 'commons-5.jpg', 'commons-6.jpg', 'commons-7.jpg', 'commons-8.jpg', 'commons-9.jpg', 'commons-10.jpg', 'repo-1.jpg', 'repo-2.jpg', 'repo-3.jpg', 'repo-4.jpg', 'repo-5.jpg', 'repo-6.jpg', 'repo-7.jpg', 'repo-8.jpg', 'repo-9.jpg', 'repo-10.jpg', 'repo-11.jpg']),
    ('salad', array['commons-1.jpg', 'commons-2.jpg', 'commons-3.jpg', 'commons-4.jpg', 'commons-5.jpg', 'commons-6.jpg', 'commons-7.jpg', 'commons-8.jpg', 'commons-9.jpg', 'commons-10.jpg', 'repo-1.jpg', 'repo-2.jpg', 'repo-3.jpg', 'repo-4.jpg']),
    ('egyptian', array['photo-1.jpg', 'photo-2.jpg', 'photo-3.jpg', 'photo-4.jpg', 'photo-5.jpg', 'photo-6.jpg', 'photo-7.jpg', 'photo-8.jpg', 'photo-9.jpg', 'photo-10.jpg']),
    ('bread', array['repo-1.jpg']),
    ('seafood', array['photo-1.jpg', 'photo-2.jpg', 'photo-3.jpg', 'photo-4.jpg', 'photo-5.jpg', 'photo-6.jpg', 'photo-7.jpg', 'photo-8.jpg', 'photo-9.jpg', 'photo-10.jpg']),
    ('dessert', array['photo-1.jpg', 'photo-2.jpg', 'photo-3.jpg', 'photo-4.jpg', 'photo-5.jpg', 'photo-6.jpg', 'photo-7.jpg', 'photo-8.jpg', 'photo-9.jpg', 'photo-10.jpg', 'photo-11.jpg', 'photo-12.jpg', 'photo-13.jpg']),
    ('drinks', array['photo-1.jpg', 'photo-2.jpg', 'photo-3.jpg', 'photo-4.jpg', 'photo-5.jpg', 'photo-6.jpg', 'photo-7.jpg', 'photo-8.jpg', 'photo-9.jpg', 'photo-10.jpg']),
    ('coffee', array['photo-1.jpg', 'photo-2.jpg', 'photo-3.jpg', 'photo-4.jpg', 'photo-5.jpg', 'photo-6.jpg', 'photo-7.jpg', 'photo-8.jpg', 'photo-9.jpg', 'photo-10.jpg']),
    ('fried', array['commons-1.jpg', 'commons-2.jpg', 'commons-3.jpg', 'commons-4.jpg', 'commons-5.jpg', 'commons-6.jpg', 'commons-7.jpg', 'commons-8.jpg', 'commons-9.jpg', 'commons-10.jpg'])
),
pooled as (
  select
    d.id,
    d.data->>'image' as image,
    substring(d.data->>'image' from '/pool/([^/]+)/[^/?#]+$') as dir,
    row_number() over (
      partition by d.restaurant_id,
                   substring(d.data->>'image' from '/pool/([^/]+)/[^/?#]+$')
      order by d.position, d.id
    ) as seq
  from dishes d
  where d.data->>'image' ~ '/images/pool/[^/]+/[^/?#]+$'
),
planned as (
  select
    pooled.id,
    pooled.image,
    regexp_replace(
      pooled.image,
      '/pool/[^/]+/[^/?#]+$',
      '/pool/' || pooled.dir || '/' ||
        pool.files[(1 + ((pooled.seq - 1) % array_length(pool.files, 1)))::int]
    ) as wanted
  from pooled
  join pool on pool.dir = pooled.dir
)
update dishes d
   set data = jsonb_set(d.data, '{image}', to_jsonb(planned.wanted))
  from planned
 where d.id = planned.id
   and planned.image <> planned.wanted;
