-- 008_menu_photo_urls: put the /images segment back on a pool photo URL.
--
-- 007 rebuilt each dish picture from its path alone, so a stored
-- https://host/images/pool/pizza/photo-6.jpg came back as a bare
-- /pool/pizza/photo-6.jpg (or, where the origin was kept, as
-- https://host/pool/pizza/photo-6.jpg). Both shapes miss the /images segment
-- the static mount serves from, so every dish fell back to the neutral tile.
-- 007 keeps the whole address in front of /pool now; this repairs the rows it
-- already wrote, in either shape.

update dishes d
   set data = jsonb_set(
     d.data,
     '{image}',
     to_jsonb(regexp_replace(d.data->>'image', '^([a-z]+://[^/]+)/pool/', '\1/images/pool/'))
   )
 where d.data->>'image' ~ '^[a-z]+://[^/]+/pool/'
   and d.data->>'image' !~ '^([a-z]+://[^/]+)?/images/pool/';

-- The same repair for a row that stored the path with no origin at all.
update dishes d
   set data = jsonb_set(d.data, '{image}', to_jsonb('/images' || (d.data->>'image')))
 where d.data->>'image' ~ '^/pool/'
   and d.data->>'image' !~ '^/images/pool/';
