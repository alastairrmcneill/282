import { serviceClient } from "../_shared/supabase.ts";
import { requireUser, UnauthorizedError } from "../_shared/firebase-auth.ts";
import { deleteStravaData } from "../_shared/strava-deletion.ts";
import { redact } from "../_shared/redact.ts";

Deno.serve(async (req) => {
  console.log("Strava disconnect:", req.method);

  let userId: string;
  try {
    userId = await requireUser(req);
  } catch (e) {
    if (e instanceof UnauthorizedError) {
      return new Response("Unauthorized", { status: 401 });
    }
    throw e;
  }

  const service = serviceClient();
  const { data: conn } = await service.from("strava_connections").select("refresh_token")
    .eq("user_id", userId).single();
  console.log("Connection:", userId, redact(conn));
  if (!conn) return new Response("Not connected", { status: 404 });

  const revoke = await fetch("https://www.strava.com/oauth/revoke", {
    method: "POST",
    headers: {
      Authorization: `Basic ${
        btoa(
          `${Deno.env.get("STRAVA_CLIENT_ID")}:${
            Deno.env.get("STRAVA_CLIENT_SECRET")
          }`,
        )
      }`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: new URLSearchParams({ token: conn.refresh_token }),
  });
  console.log("Strava revoke:", userId, revoke.status);
  // Keep the tokens if revoking failed, so the user can retry.
  if (!revoke.ok) return new Response("Strava revoke failed", { status: 502 });

  try {
    await deleteStravaData(service, userId);
  } catch (e) {
    console.error(e);
    return new Response("Failed to delete Strava data", { status: 500 });
  }
  console.log("Strava data deleted:", userId);
  return new Response(JSON.stringify({ ok: true }), {
    headers: { "Content-Type": "application/json" },
  });
});
