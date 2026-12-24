-- Runs strava-job-processor every minute so queued webhook jobs get processed.
-- Uses the same per-environment vault secrets as
-- 20260715120000_report_and_feedback_email_triggers.sql:
-- edge_function_base_url and edge_function_invoke_key.

CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS pg_net;

SELECT cron.schedule(
  'strava_job_processor',
  '* * * * *',
  $$
  SELECT net.http_post(
    url := (SELECT decrypted_secret FROM vault.decrypted_secrets WHERE name = 'edge_function_base_url')
      || '/functions/v1/strava-job-processor',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer '
        || (SELECT decrypted_secret FROM vault.decrypted_secrets WHERE name = 'edge_function_invoke_key')
    ),
    timeout_milliseconds := 60000
  )
  WHERE EXISTS (SELECT 1 FROM public.jobs WHERE status = 'queued' AND run_after <= now());
  $$
);
