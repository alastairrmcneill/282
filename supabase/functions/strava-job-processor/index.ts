import { SupabaseClient } from "https://esm.sh/@supabase/supabase-js@2";
import { serviceClient } from "../_shared/supabase.ts";
import { getValidAccessToken } from "../_shared/strava-token.ts";
import { redact } from "../_shared/redact.ts";
import {
  StravaApiActivity,
  toStravaActivityRow,
} from "../_shared/strava-activity.ts";

function decodePolyline(str: string) {
  let index = 0, lat = 0, lng = 0;
  const coords: [number, number][] = [];
  const nextDelta = () => {
    let shift = 0, result = 0, byte;
    do {
      byte = str.charCodeAt(index++) - 63;
      result |= (byte & 0x1f) << shift;
      shift += 5;
    } while (byte >= 0x20);
    return (result & 1) ? ~(result >> 1) : (result >> 1);
  };
  while (index < str.length) {
    lat += nextDelta();
    lng += nextDelta();
    coords.push([lat / 1e5, lng / 1e5]);
  }
  return coords;
}

function haversineM(lat1: number, lon1: number, lat2: number, lon2: number) {
  const R = 6371000, toRad = (d: number) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1), dLon = toRad(lon2 - lon1);
  const a = Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

/** Ids of the munros the route passed. Mirrors match_strava_activity.dart. */
// deno-lint-ignore no-explicit-any
function matchActivity(activity: StravaApiActivity, munros: any[], config: any): number[] {
  if (activity.manual) return [];
  if (!config.candidate_types.includes(activity.type)) return [];
  const box = config.bounding_box;
  const inBox = (point?: [number, number] | null) => {
    const [lat, lng] = point ?? [];
    return lat! >= box.sw_lat && lat! <= box.ne_lat && lng! >= box.sw_lng &&
      lng! <= box.ne_lng;
  };
  if (!(inBox(activity.start_latlng) || inBox(activity.end_latlng))) return [];
  if ((activity.elev_high ?? 0) < config.elev_high_threshold_m) return [];
  if (!activity.map?.polyline) return [];

  const points = decodePolyline(activity.map.polyline);
  return munros
    .filter((munro) =>
      points.some(([lat, lng]) =>
        haversineM(lat, lng, munro.lat, munro.lng) < config.radius_m
      )
    )
    .map((munro) => munro.id);
}

/** Fetches the activity an event refers to and queues any munros for review. */
async function processEvent(
  supabase: SupabaseClient,
  event: { owner_id: number; object_id: number },
  // deno-lint-ignore no-explicit-any
  munros: any[],
  // deno-lint-ignore no-explicit-any
  config: any,
) {
  const { data: conn, error: connError } = await supabase
    .from("strava_connections").select("*")
    .eq("strava_athlete_id", event.owner_id).is("revoked_at", null).single();
  if (connError) throw connError;
  console.log("Connection:", redact(conn));

  const token = await getValidAccessToken(supabase, conn);
  const res = await fetch(
    `https://www.strava.com/api/v3/activities/${event.object_id}`,
    { headers: { Authorization: `Bearer ${token}` } },
  );
  console.log("Strava activity response:", event.object_id, res.status);
  if (!res.ok) throw new Error(`Failed to fetch activity: ${res.status}`);

  const activity: StravaApiActivity = await res.json();
  const munroIds = matchActivity(activity, munros, config);
  console.log("Matches:", {
    userId: conn.user_id,
    activityId: activity.id,
    type: activity.type,
    munroIds,
  });
  if (!munroIds.length) return;

  const { error: activityError } = await supabase.from("strava_activities")
    .upsert({ ...toStravaActivityRow(activity), user_id: conn.user_id });
  if (activityError) throw activityError;

  const { error: matchError } = await supabase.from("munro_matches").upsert(
    munroIds.map((munroId) => ({
      user_id: conn.user_id,
      munro_id: munroId,
      strava_activity_id: activity.id,
    })),
    { onConflict: "user_id,munro_id,strava_activity_id" },
  );
  if (matchError) throw matchError;
  console.log("Saved matches for activity:", activity.id);
}

Deno.serve(async () => {
  const supabase = serviceClient();

  const [config, munros, jobs] = await Promise.all([
    supabase.from("strava_matching_config").select("*").single(),
    supabase.from("munros").select("id, lat, lng"),
    supabase.from("jobs").select("id, payload").eq("status", "queued")
      .order("created_at").limit(5),
  ]);
  const loadError = config.error ?? munros.error ?? jobs.error;
  if (loadError) {
    console.error("Failed to load:", loadError);
    return new Response("Failed to load", { status: 500 });
  }

  console.log("Config:", redact(config.data));
  console.log("Loaded:", { munros: munros.data!.length, jobs: redact(jobs.data) });

  const setStatus = async (id: string, status: string) => {
    const { error } = await supabase.from("jobs").update({ status }).eq("id", id);
    if (error) console.error(`Failed to mark job ${id} ${status}:`, error);
  };

  for (const job of jobs.data!) {
    await setStatus(job.id, "running");
    try {
      await processEvent(supabase, job.payload, munros.data!, config.data);
      await setStatus(job.id, "done");
      console.log("Job done:", job.id);
    } catch (e) {
      console.error(`Job ${job.id} failed:`, e);
      await setStatus(job.id, "failed");
    }
  }

  return new Response("ok");
});
