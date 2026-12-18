-- ============================================================================
-- Posts: a private-profile author's posts are hidden from everyone but them.
--
-- 20261218120000 let a connected viewer (follow in either direction) still see
-- a private-profile author's posts. The users table hides a private profile
-- from connected viewers too, so they got the post but a broken profile link,
-- and it matches the likes/comments/reviews/photos rules (public-or-self).
--
-- A friends-only post from a public-profile author still needs a connection.
-- To roll back, re-run the policy from 20261218120000.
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
    AND public.is_profile_public_or_self(author_id, (select auth.jwt() ->> 'sub'))
    AND (
      privacy = 'public'
      OR (
        privacy = 'friends'
        AND public.is_connected(author_id, (select auth.jwt() ->> 'sub'))
      )
    )
  )
);
