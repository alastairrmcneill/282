import { getValidAccessToken } from "./strava-token.ts";

const expired = { user_id: "a", refresh_token: "r", token_expires_at: "2000-01-01T00:00:00Z" };

async function changes(body: unknown) {
  const changed: string[] = [];
  const supabase = {
    from: (table: string) => ({
      delete: () => ({ eq: () => (changed.push(`delete ${table}`), Promise.resolve({ error: null })) }),
      update: () => ({ eq: () => (changed.push(`update ${table}`), Promise.resolve({ error: null })) }),
    }),
  };
  const realFetch = globalThis.fetch;
  globalThis.fetch = () => Promise.resolve(new Response(JSON.stringify(body), { status: 400 }));
  try {
    // deno-lint-ignore no-explicit-any
    await getValidAccessToken(supabase as any, expired);
  } catch (_) {
    // A refused refresh always throws.
  } finally {
    globalThis.fetch = realFetch;
  }
  return changed.join();
}

Deno.test("deletes data only when Strava names the refresh token", async () => {
  const cases: [unknown, string][] = [
    [
      { errors: [{ field: "refresh_token" }] },
      "delete munro_matches,delete strava_activities,delete strava_connections",
    ],
    [{ errors: [{ field: "client_secret" }] }, "update strava_connections"],
  ];
  for (const [body, expected] of cases) {
    const actual = await changes(body);
    if (actual !== expected) throw new Error(`got "${actual}"`);
  }
});
