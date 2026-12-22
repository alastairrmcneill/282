-- ============================================================================
-- Hide posts from private-profile authors from viewers they aren't connected to.
--
-- Before: posts_select_authenticated only looked at the post's own privacy, so a
-- public post by a private-profile user still appeared in the global feed while
-- their profile, likes, comments and followers were hidden by RLS (broken
-- profile link, empty likes list).
--
-- Extends the policy from 20260729140600_posts_hide_shadowed.sql. To roll back,
-- re-run the policy from that file.
-- ============================================================================

DROP POLICY IF EXISTS "posts_select_authenticated" ON posts;
CREATE POLICY "posts_select_authenticated"
ON posts
FOR SELECT
TO authenticated
USING (
  author_id = (select auth.jwt() ->> 'sub')
  OR (
    NOT public.is_shadowed_user(author_id)
    AND (
      public.is_profile_public_or_self(author_id, (select auth.jwt() ->> 'sub'))
      OR public.is_connected(author_id, (select auth.jwt() ->> 'sub'))
    )
    AND (
      privacy = 'public'
      OR (
        privacy = 'friends'
        AND public.is_connected(author_id, (select auth.jwt() ->> 'sub'))
      )
    )
  )
);
