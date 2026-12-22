-- ============================================================================
-- Hide munro photos from private-profile and shadowed authors.
--
-- likes, comments, reviews and munro_completions already require the author's
-- profile to be public (or the viewer to be the author). munro_pictures only
-- looked at the photo's own privacy, so a private-profile user's public photos
-- still showed on munro pages.
--
-- Shadowed test accounts (see 20260729140000_users_is_shadowed_flag.sql) were
-- skipped for this table; their photos are hidden from everyone but themselves.
--
-- Same rule as likes/comments/reviews: public-or-self, no connected carve-out.
-- A friends-only photo still needs a connection on top of a public profile.
-- To roll back, re-run the policies from
-- 20260107074749_add_munro_pictures_anon_select_policy.sql and
-- 20260714100000_rls_security_and_perf_fixes.sql (section 3b).
-- ============================================================================

DROP POLICY IF EXISTS "munro_pictures_select_authenticated" ON munro_pictures;
CREATE POLICY "munro_pictures_select_authenticated"
ON munro_pictures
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

DROP POLICY IF EXISTS "munro_pictures_select_anon" ON munro_pictures;
CREATE POLICY "munro_pictures_select_anon"
ON munro_pictures
FOR SELECT
TO anon
USING (
  privacy = 'public'
  AND NOT public.is_shadowed_user(author_id)
  AND public.is_profile_public_or_self(author_id, NULL::text)
);
