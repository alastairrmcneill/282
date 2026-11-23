-- ============================================================================
-- Year in Review RPC.
--
-- Personal climbing stats (summits, height, regions, busiest month, ...) are
-- computed on the device from munro_completions + munros, which the app
-- already loads. This RPC only returns what the client can't cheaply work out:
-- social activity for the year and how the caller compares to the community.
--
-- Security: SECURITY DEFINER because the community comparison has to aggregate
-- over every user's completions, which RLS would otherwise hide. The function
-- takes no user id -- the caller is always auth.jwt() ->> 'sub' -- and only
-- returns the caller's own counts plus anonymous community aggregates, so it
-- cannot be used to read anyone else's data. Shadowed (test/review) accounts
-- are excluded from every count that involves other users.
--
-- The year boundary uses Europe/London so it matches what UK users see in the
-- app.
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_mc_date_time_completed
  ON public.munro_completions (date_time_completed);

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
  year_completions AS (
    SELECT mc.user_id, mc.munro_id
    FROM public.munro_completions mc
    JOIN public.users u ON u.id = mc.user_id
    CROSS JOIN bounds b
    WHERE mc.date_time_completed >= b.starts_at
      AND mc.date_time_completed < b.ends_at
      AND (NOT u.is_shadowed OR u.id = (SELECT id FROM caller))
  ),
  per_user AS (
    SELECT user_id, count(*) AS summits
    FROM year_completions
    GROUP BY user_id
  ),
  me AS (
    SELECT coalesce((SELECT summits FROM per_user WHERE user_id = (SELECT id FROM caller)), 0) AS summits
  ),
  top_munro AS (
    SELECT munro_id
    FROM year_completions
    GROUP BY munro_id
    ORDER BY count(*) DESC, munro_id
    LIMIT 1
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
      JOIN public.users u ON u.id = l.user_id
      CROSS JOIN bounds b
      WHERE p.author_id = (SELECT id FROM caller)
        AND l.user_id <> p.author_id
        AND NOT u.is_shadowed
        AND l.date_time_created >= b.starts_at AND l.date_time_created < b.ends_at
    ),
    (
      SELECT count(*)
      FROM public.comments c
      JOIN public.posts p ON p.id = c.post_id
      JOIN public.users u ON u.id = c.author_id
      CROSS JOIN bounds b
      WHERE p.author_id = (SELECT id FROM caller)
        AND c.author_id <> p.author_id
        AND NOT u.is_shadowed
        AND c.date_time_created >= b.starts_at AND c.date_time_created < b.ends_at
    ),
    (
      SELECT count(*)
      FROM public.followers f
      JOIN public.users u ON u.id = f.source_id
      CROSS JOIN bounds b
      WHERE f.target_id = (SELECT id FROM caller)
        AND NOT u.is_shadowed
        AND f.date_time_followed >= b.starts_at AND f.date_time_followed < b.ends_at
    ),
    (SELECT count(*) FROM per_user),
    (SELECT count(*) FROM year_completions),
    (SELECT munro_id FROM top_munro),
    (SELECT summits FROM me),
    -- Share of this year's climbers who logged fewer summits than the caller.
    CASE
      WHEN (SELECT summits FROM me) = 0 THEN 0
      ELSE (
        SELECT (100 * count(*) FILTER (WHERE pu.summits < (SELECT summits FROM me)) / count(*))::int
        FROM per_user pu
      )
    END
  WHERE (SELECT id FROM caller) IS NOT NULL;
$$;

REVOKE ALL ON FUNCTION public.get_year_in_review(int) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_year_in_review(int) TO authenticated;
