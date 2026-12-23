import { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { getValidAccessToken } from "./strava-token.ts";

/** Deletes everything held from Strava for this user. Throws if any delete fails. */
export async function deleteStravaData(supabase: SupabaseClient, userId: string) {
  // Children first, for the foreign keys.
  for (const table of ["munro_matches", "strava_activities", "strava_connections"]) {
    const { error } = await supabase.from(table).delete().eq("user_id", userId);
    if (error) throw new Error(`Failed to delete ${table}: ${error.message}`);
  }
}

// The webhook is public, so a deauthorisation event is only trusted once Strava refuses the tokens.
// deno-lint-ignore no-explicit-any
async function isRevoked(supabase: SupabaseClient, conn: any): Promise<boolean> {
  let token: string;
  try {
    token = await getValidAccessToken(supabase, conn);
  } catch (e) {
    if (e instanceof Error && e.message.endsWith(": 400")) return true;
    throw e;
  }
  const res = await fetch("https://www.strava.com/api/v3/athlete", {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (res.status === 401) return true;
  if (res.ok) return false;
  throw new Error(`Could not check Strava authorisation: ${res.status}`);
}

export async function handleDeauthorisation(supabase: SupabaseClient, athleteId: number) {
  const { data: conn, error } = await supabase.from("strava_connections")
    .select("*").eq("strava_athlete_id", athleteId).maybeSingle();
  if (error) throw new Error(`Failed to load connection: ${error.message}`);
  if (conn && await isRevoked(supabase, conn)) await deleteStravaData(supabase, conn.user_id);
}
