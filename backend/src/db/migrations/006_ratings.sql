-- 006_ratings: the rating on a row comes from the reviews, or it does not exist.
--
-- The original seed wrote invented numbers onto the eight catalog restaurants
-- and their dishes (Pizza 31 carried ratingCount 2300 with 14 real reviews), and
-- the API passed the stored ratingCount straight through, so a card said 2.3K
-- and the review tab said 14. Two rules from here on:
--
--   * a restaurant's rating and count are the average and the count of its
--     review rows, and a restaurant with no reviews has a null rating;
--   * a dish carries no rating at all, because nothing reviews a dish.
--
-- The API computes both from the reviews table on every response; this rewrite
-- makes the stored rows agree, so nothing that reads a row directly can serve an
-- invented number either.

update restaurants r
set data = jsonb_set(
      jsonb_set(r.data, '{rating}', to_jsonb(s.average)),
      '{ratingCount}', to_jsonb(s.total)
    )
from (
  select restaurant_id,
         round(avg(rating)::numeric, 1) as average,
         count(*)::int as total
  from reviews
  group by restaurant_id
) s
where s.restaurant_id = r.id;

update restaurants r
set data = jsonb_set(
      jsonb_set(r.data, '{rating}', 'null'::jsonb),
      '{ratingCount}', '0'::jsonb
    )
where not exists (select 1 from reviews v where v.restaurant_id = r.id);

update dishes
set data = jsonb_set(
      jsonb_set(data, '{rating}', 'null'::jsonb),
      '{ratingCount}', '0'::jsonb
    );
