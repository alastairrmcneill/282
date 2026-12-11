-- ============================================================================
-- Year in review: community stats for the calling user.
--
-- Returns, for one calendar year:
--   total_munros_climbed -- every completion logged that year (repeats count)
--   percentile           -- % of other climbers that year the caller logged
--                           strictly more completions than (0-100). NULL when
--                           the caller has no completions that year or there
--                           is nobody else to compare against.
--   climber_count        -- users with at least one completion that year
--                           (shadowed accounts excluded, caller included)
--   most_climbed_munro_id -- munro with the most completions that year;
--                           ties broken by lowest id. NULL if no completions.
--
-- "Climbers" = users with at least one completion in the year, so inactive
-- sign-ups don't inflate everyone's percentile. Shadowed (test/review)
-- accounts are excluded, except the caller's own.
--
-- SECURITY DEFINER on purpose: munro_completions RLS hides private profiles,
-- which would skew the percentile. Only aggregates leave the function, never
-- per-user rows.
-- ============================================================================

-- Year-range scans across all users; idx_mc_user_date leads with user_id.
CREATE INDEX IF NOT EXISTS idx_mc_date_user
  ON public.munro_completions (date_time_completed, user_id);

DROP FUNCTION IF EXISTS public.get_year_in_review_community(int);

CREATE FUNCTION public.get_year_in_review_community(
  p_year int DEFAULT NULL
)
RETURNS TABLE (
  total_munros_climbed bigint,
  percentile int,
  climber_count bigint,
  most_climbed_munro_id int
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  WITH params AS (
    SELECT
      (SELECT auth.jwt() ->> 'sub') AS viewer_id,
      make_timestamptz(
        coalesce(p_year, extract(year FROM now())::int), 1, 1, 0, 0, 0, 'UTC'
      ) AS year_start
  ),
  year_completions AS (
    SELECT mc.user_id, mc.munro_id
    FROM public.munro_completions mc
    JOIN public.users u ON u.id = mc.user_id
    CROSS JOIN params p
    WHERE mc.date_time_completed >= p.year_start
      AND mc.date_time_completed < p.year_start + interval '1 year'
      AND (NOT u.is_shadowed OR u.id = p.viewer_id)
  ),
  counts AS (
    SELECT yc.user_id, count(*) AS n
    FROM year_completions yc
    GROUP BY yc.user_id
  ),
  top_munro AS (
    SELECT yc.munro_id
    FROM year_completions yc
    GROUP BY yc.munro_id
    ORDER BY count(*) DESC, yc.munro_id
    LIMIT 1
  ),
  me AS (
    SELECT
      p.viewer_id,
      coalesce((SELECT c.n FROM counts c WHERE c.user_id = p.viewer_id), 0) AS n
    FROM params p
  )
  SELECT
    coalesce(sum(c.n), 0)::bigint,
    CASE
      WHEN me.n = 0 THEN NULL
      ELSE floor(
        100.0 * count(*) FILTER (WHERE c.n < me.n)
        / nullif(count(*) FILTER (WHERE c.user_id <> me.viewer_id), 0)
      )::int
    END,
    count(c.user_id)::bigint,
    (SELECT tm.munro_id FROM top_munro tm)
  FROM me
  LEFT JOIN counts c ON true
  GROUP BY me.viewer_id, me.n;
$$;

REVOKE ALL ON FUNCTION public.get_year_in_review_community(int) FROM public, anon;
GRANT EXECUTE ON FUNCTION public.get_year_in_review_community(int) TO authenticated;
