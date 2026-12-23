-- Without cascade, deleting a user with Strava data fails on these foreign keys.
ALTER TABLE public.strava_connections
  DROP CONSTRAINT strava_connections_user_id_fkey,
  ADD CONSTRAINT strava_connections_user_id_fkey
    FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

ALTER TABLE public.strava_activities
  DROP CONSTRAINT strava_activities_user_id_fkey,
  ADD CONSTRAINT strava_activities_user_id_fkey
    FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;

ALTER TABLE public.munro_matches
  DROP CONSTRAINT munro_matches_user_id_fkey,
  ADD CONSTRAINT munro_matches_user_id_fkey
    FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE,
  DROP CONSTRAINT munro_matches_strava_activity_id_fkey,
  ADD CONSTRAINT munro_matches_strava_activity_id_fkey
    FOREIGN KEY (strava_activity_id) REFERENCES public.strava_activities(id) ON DELETE CASCADE;
