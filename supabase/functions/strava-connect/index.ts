import { serviceClient } from "../_shared/supabase.ts";
import { requestStravaToken } from "../_shared/strava-token.ts";
import { redact } from "../_shared/redact.ts";

const CALLBACK_URL_SCHEME = "twoeightwo://strava-connect";

function errorRedirect(message: string) {
  const location = `${CALLBACK_URL_SCHEME}?status=error&message=${
    encodeURIComponent(message)
  }`;
  return Response.redirect(location, 302);
}

Deno.serve(async (req) => {
  const url = new URL(req.url);
  const code = url.searchParams.get("code");
  const userId = url.searchParams.get("state");

  console.log("Strava connect:", { userId, hasCode: !!code });

  if (!code || !userId) {
    console.error("Missing code or userId:", { userId, hasCode: !!code });
    return errorRedirect("Missing authorization code. Please try again.");
  }

  const tokenRes = await requestStravaToken({
    grant_type: "authorization_code",
    code,
  });
  const tokens = await tokenRes.json();
  if (!tokenRes.ok || !tokens.access_token || !tokens.athlete?.id) {
    console.error("Strava token exchange failed:", tokenRes.status, redact(tokens));
    return errorRedirect(
      "Strava rejected the authorization request. Please try connecting again.",
    );
  }

  console.log("Strava token exchanged:", {
    userId,
    athleteId: tokens.athlete.id,
    expiresAt: tokens.expires_at,
  });

  const supabase = serviceClient();
  const saveConnection = () => supabase.from("strava_connections").upsert({
    user_id: userId,
    strava_athlete_id: tokens.athlete.id,
    access_token: tokens.access_token,
    refresh_token: tokens.refresh_token,
    token_expires_at: new Date(tokens.expires_at * 1000).toISOString(),
    revoked_at: null,
  }, { onConflict: "user_id" });

  let { error } = await saveConnection();
  // A new anonymous account may still be writing its users row (foreign key violation).
  for (let attempt = 0; attempt < 10 && error?.code === "23503"; attempt++) {
    await new Promise((resolve) => setTimeout(resolve, 500));
    ({ error } = await saveConnection());
  }

  if (error) {
    console.error("strava_connections upsert failed:", error);
    if (error.code === "23505") {
      // strava_athlete_id is unique — this Strava account is already linked to a different 282 user
      return errorRedirect(
        "This Strava account is already connected to a different 282 account. Disconnect it there first, or sign in with that account instead.",
      );
    }
    return errorRedirect(
      "Something went wrong saving your Strava connection. Please try again.",
    );
  }

  console.log("Strava connected:", userId);
  return Response.redirect(`${CALLBACK_URL_SCHEME}?status=success`, 302);
});
