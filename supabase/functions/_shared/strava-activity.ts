export interface StravaApiActivity {
  id: number;
  type: string;
  name: string;
  manual?: boolean;
  start_date_local: string;
  elapsed_time: number;
  distance: number;
  total_elevation_gain: number;
  elev_high?: number;
  start_latlng?: [number, number] | null;
  end_latlng?: [number, number] | null;
  map?: { polyline?: string | null; summary_polyline?: string | null };
}

/** The strava_activities columns, also the base of what a history scan returns. */
export function toStravaActivityRow(activity: StravaApiActivity) {
  return {
    id: activity.id,
    activity_type: activity.type,
    name: activity.name,
    start_date: activity.start_date_local,
    duration_s: activity.elapsed_time,
    distance_m: activity.distance,
    elevation_gain_m: activity.total_elevation_gain,
  };
}
