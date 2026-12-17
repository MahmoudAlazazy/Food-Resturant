-- 008_menu_photo_urls: put the /images segment back on a pool photo URL.
--
-- 007 rebuilt each dish picture from its path alone, so a stored
-- https://host/images/pool/pizza/photo-6.jpg came back as
-- https://host/pool/pizza/photo-6.jpg and every dish fell back to the neutral
-- tile. 007 now keeps the origin and the path in front of /pool; this repairs
-- the rows it already wrote.

update dishes d
   set data = jsonb_set(
     d.data,
     '{image}',
     to_jsonb(regexp_replace(d.data->>'image', '^([a-z]+://[^/]+)/pool/', '\1/images/pool/'))
   )
 where d.data->>'image' ~ '^[a-z]+://[^/]+/pool/';
