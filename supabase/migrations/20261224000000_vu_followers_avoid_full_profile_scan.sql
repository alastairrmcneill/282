-- vu_profiles is a security_barrier view, so Postgres can't push the join on id
-- into it: every read of vu_followers computed the stats of every user, twice,
-- and could hit the statement timeout (Sentry 282-APP-13R). Join users directly
-- and count munros only for the people in the matching rows.
--
-- CREATE OR REPLACE (same columns, same types) keeps the existing grants.
CREATE OR REPLACE VIEW vu_followers
WITH (security_invoker = true, security_barrier = true) AS
SELECT
  f.*,
  s.display_name AS source_display_name,
  s.profile_picture_url AS source_profile_picture_url,
  sc.munros_completed AS source_munros_completed,
  t.display_name AS target_display_name,
  t.profile_picture_url AS target_profile_picture_url,
  t.search_name AS target_search_name,
  tc.munros_completed AS target_munros_completed
FROM followers f
LEFT JOIN users s ON s.id = f.source_id
LEFT JOIN users t ON t.id = f.target_id
LEFT JOIN LATERAL (
  SELECT COUNT(DISTINCT m.munro_id) AS munros_completed
  FROM munro_completions m
  WHERE m.user_id = s.id
) sc ON s.id IS NOT NULL
LEFT JOIN LATERAL (
  SELECT COUNT(DISTINCT m.munro_id) AS munros_completed
  FROM munro_completions m
  WHERE m.user_id = t.id
) tc ON t.id IS NOT NULL;
