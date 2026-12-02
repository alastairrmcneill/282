-- ============================================================================
-- Year in Review RPC.
--
-- Personal climbing stats (summits, height, regions, busiest month, ...) are
-- computed on the device from munro_completions + munros, which the app
-- already loads. This RPC only returns what the client can't cheaply work out:
-- social activity for the year and how the caller compares to the community.
--
-- Performance (measured on 282 Dev, 2026-11-28, heaviest user, 2025):
--   - A first version aggregated every completion of the year across all
--     users on every call: 1,051ms total, ~640ms of it in that community
--     aggregate. That cost is the same for every caller and grows with total
--     app activity -- exactly the wrong shape for a December burst.
--   - Fix: the community side is precomputed into two small materialized
--     views (one row per user-year and per munro-year, current + previous
--     year only: ~1.6k and ~560 rows on Dev), refreshed hourly by pg_cron
--     like the existing vu_munros / mv_munros_commonly_climbed_with jobs.
--     Refresh cost on Dev: 50-360ms once an hour instead of per call.
--   - The per-caller counts stay live (always fresh) and are all indexed
--     lookups on the caller's own rows. Shadowed users are excluded with
--     NOT IN (hashed subplan over a handful of ids) instead of joining users
--     per row: the followers count for a 1.9k-follower user went from 160ms
--     / 4,455 buffers to 57ms / 112 buffers.
--   - Community stats can be up to an hour stale; fine for a yearly recap.
--     The caller's own summit count is live, so percentile compares a live
--     number against an hour-old distribution.
--
-- Security: SECURITY DEFINER because the community comparison reads other
-- users' aggregated completions, which RLS would otherwise hide. The
-- function takes no user id -- the caller is always auth.jwt() ->> 'sub' --
-- and only returns the caller's own counts plus anonymous community
-- aggregates. The materialized views are not exposed to the Data API.
-- Shadowed (test/review) accounts are excluded from every count that
-- involves other users.
--
-- The year boundary uses Europe/London so it matches what UK users see in the
-- app.
-- ============================================================================

-- --------------------------------------------------------------------------
-- 1. Precomputed community aggregates (current + previous year, so January
--    can still review the year just gone).
-- --------------------------------------------------------------------------
CREATE MATERIALIZED VIEW public.mv_year_in_review_user_summits AS
SELECT
  extract(year FROM mc.date_time_completed AT TIME ZONE 'Europe/London')::int AS year,
  mc.user_id,
  count(*) AS summits
FROM public.munro_completions mc
WHERE mc.date_time_completed >= make_timestamptz(
        extract(year FROM now() AT TIME ZONE 'Europe/London')::int - 1, 1, 1, 0, 0, 0, 'Europe/London')
  AND mc.user_id NOT IN (SELECT id FROM public.users WHERE is_shadowed)
GROUP BY 1, 2;

-- Unique index is required for REFRESH ... CONCURRENTLY.
CREATE UNIQUE INDEX mv_year_in_review_user_summits_year_user_idx
  ON public.mv_year_in_review_user_summits (year, user_id);
CREATE INDEX mv_year_in_review_user_summits_year_summits_idx
  ON public.mv_year_in_review_user_summits (year, summits);

CREATE MATERIALIZED VIEW public.mv_year_in_review_munro_summits AS
SELECT
  extract(year FROM mc.date_time_completed AT TIME ZONE 'Europe/London')::int AS year,
  mc.munro_id,
  count(*) AS summits
FROM public.munro_completions mc
WHERE mc.date_time_completed >= make_timestamptz(
        extract(year FROM now() AT TIME ZONE 'Europe/London')::int - 1, 1, 1, 0, 0, 0, 'Europe/London')
  AND mc.user_id NOT IN (SELECT id FROM public.users WHERE is_shadowed)
GROUP BY 1, 2;

CREATE UNIQUE INDEX mv_year_in_review_munro_summits_year_munro_idx
  ON public.mv_year_in_review_munro_summits (year, munro_id);

-- Only the SECURITY DEFINER function below reads these.
REVOKE ALL ON public.mv_year_in_review_user_summits FROM PUBLIC, anon, authenticated;
REVOKE ALL ON public.mv_year_in_review_munro_summits FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.mv_year_in_review_user_summits TO service_role;
GRANT SELECT ON public.mv_year_in_review_munro_summits TO service_role;

-- Hourly at :45, alongside the existing :00 / :30 matview refreshes.
SELECT cron.schedule(
  'refresh_mv_year_in_review',
  '45 * * * *',
  'REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_year_in_review_user_summits;
   REFRESH MATERIALIZED VIEW CONCURRENTLY public.mv_year_in_review_munro_summits;'
);

-- --------------------------------------------------------------------------
-- 2. RPC.
-- --------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_year_in_review(p_year int)
RETURNS TABLE (
  year int,
  posts_count bigint,
  photos_count bigint,
  reviews_count bigint,
  likes_received bigint,
  comments_received bigint,
  new_followers bigint,
  community_climbers bigint,
  community_summits bigint,
  community_top_munro_id int,
  user_summits bigint,
  percentile int
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  WITH
  caller AS (
    SELECT (SELECT auth.jwt() ->> 'sub') AS id
  ),
  bounds AS (
    SELECT
      make_timestamptz(p_year, 1, 1, 0, 0, 0, 'Europe/London') AS starts_at,
      make_timestamptz(p_year + 1, 1, 1, 0, 0, 0, 'Europe/London') AS ends_at
  ),
  shadowed AS (
    SELECT id FROM public.users WHERE is_shadowed
  ),
  me AS (
    SELECT count(*) AS summits
    FROM public.munro_completions mc, bounds b
    WHERE mc.user_id = (SELECT id FROM caller)
      AND mc.date_time_completed >= b.starts_at
      AND mc.date_time_completed < b.ends_at
  ),
  community AS (
    SELECT
      count(*) AS climbers,
      coalesce(sum(s.summits), 0) AS summits,
      count(*) FILTER (WHERE s.summits < (SELECT summits FROM me)) AS climbers_below
    FROM public.mv_year_in_review_user_summits s
    WHERE s.year = p_year
  )
  SELECT
    p_year,
    (
      SELECT count(*)
      FROM public.posts p, bounds b
      WHERE p.author_id = (SELECT id FROM caller)
        AND p.date_time_created >= b.starts_at AND p.date_time_created < b.ends_at
    ),
    (
      SELECT count(*)
      FROM public.munro_pictures mp, bounds b
      WHERE mp.author_id = (SELECT id FROM caller)
        AND mp.date_time_created >= b.starts_at AND mp.date_time_created < b.ends_at
    ),
    (
      SELECT count(*)
      FROM public.reviews r, bounds b
      WHERE r.author_id = (SELECT id FROM caller)
        AND r.date_time_created >= b.starts_at AND r.date_time_created < b.ends_at
    ),
    (
      SELECT count(*)
      FROM public.likes l
      JOIN public.posts p ON p.id = l.post_id
      CROSS JOIN bounds b
      WHERE p.author_id = (SELECT id FROM caller)
        AND l.user_id <> p.author_id
        AND l.user_id NOT IN (SELECT id FROM shadowed)
        AND l.date_time_created >= b.starts_at AND l.date_time_created < b.ends_at
    ),
    (
      SELECT count(*)
      FROM public.comments c
      JOIN public.posts p ON p.id = c.post_id
      CROSS JOIN bounds b
      WHERE p.author_id = (SELECT id FROM caller)
        AND c.author_id <> p.author_id
        AND c.author_id NOT IN (SELECT id FROM shadowed)
        AND c.date_time_created >= b.starts_at AND c.date_time_created < b.ends_at
    ),
    (
      SELECT count(*)
      FROM public.followers f, bounds b
      WHERE f.target_id = (SELECT id FROM caller)
        AND f.source_id NOT IN (SELECT id FROM shadowed)
        AND f.date_time_followed >= b.starts_at AND f.date_time_followed < b.ends_at
    ),
    (SELECT climbers FROM community),
    (SELECT summits FROM community)::bigint,
    (
      SELECT ms.munro_id
      FROM public.mv_year_in_review_munro_summits ms
      WHERE ms.year = p_year
      ORDER BY ms.summits DESC, ms.munro_id
      LIMIT 1
    ),
    (SELECT summits FROM me),
    -- Share of this year's climbers who logged fewer summits than the caller.
    CASE
      WHEN (SELECT summits FROM me) = 0 OR (SELECT climbers FROM community) = 0 THEN 0
      ELSE (100 * (SELECT climbers_below FROM community) / (SELECT climbers FROM community))::int
    END
  WHERE (SELECT id FROM caller) IS NOT NULL;
$$;

REVOKE ALL ON FUNCTION public.get_year_in_review(int) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_year_in_review(int) TO authenticated;
