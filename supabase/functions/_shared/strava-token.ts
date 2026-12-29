import { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { deleteStravaData } from "./strava-deletion.ts";
import { redact } from "./redact.ts";

const REFRESH_BUFFER_SECONDS = 300; // refresh 5 min before actual expiry, not exactly at it

export function requestStravaToken(grant: Record<string, string>) {
    return fetch("https://www.strava.com/oauth/token", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: new URLSearchParams({
            client_id: Deno.env.get("STRAVA_CLIENT_ID")!,
            client_secret: Deno.env.get("STRAVA_CLIENT_SECRET")!,
            ...grant,
        }),
    });
}

/** Returns a valid access token for this connection, refreshing via Strava if it's expired or close to it. */
export async function getValidAccessToken(
    supabase: SupabaseClient,
    conn: any,
): Promise<string> {
    const expiresAt = new Date(conn.token_expires_at).getTime();
    const now = Date.now();

    if (expiresAt - now > REFRESH_BUFFER_SECONDS * 1000) {
        return conn.access_token; // still valid, no call needed
    }

    console.log("Refreshing Strava token for user:", conn.user_id);
    const res = await requestStravaToken({
        grant_type: "refresh_token",
        refresh_token: conn.refresh_token,
    });

    if (!res.ok) {
        console.error("Strava token refresh failed:", conn.user_id, res.status);
        // A 400 means Strava refused the request. Only delete when it names the refresh
        // token, so a misconfigured client secret can't wipe everyone's data.
        if (res.status === 400) {
            const body = await res.json().catch(() => null);
            // deno-lint-ignore no-explicit-any
            if (body?.errors?.some((e: any) => e.field === "refresh_token")) {
                await deleteStravaData(supabase, conn.user_id);
            } else {
                await supabase.from("strava_connections").update({
                    revoked_at: new Date().toISOString(),
                }).eq("user_id", conn.user_id);
            }
        }
        throw new Error(`Strava token refresh failed: ${res.status}`);
    }

    const tokens = await res.json();
    console.log("Strava token refreshed:", conn.user_id, redact(tokens));

    // Strava may or may not rotate the refresh token on each use — always persist whatever comes back
    await supabase.from("strava_connections").update({
        access_token: tokens.access_token,
        refresh_token: tokens.refresh_token,
        token_expires_at: new Date(tokens.expires_at * 1000).toISOString(),
    }).eq("user_id", conn.user_id);

    return tokens.access_token;
}
