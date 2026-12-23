import { handleDeauthorisation } from "./strava-deletion.ts";

const conn = { user_id: "a", access_token: "t", token_expires_at: "2999-01-01T00:00:00Z" };

async function deletedTables(stravaStatus: number) {
  const deleted: string[] = [];
  const supabase = {
    from: (table: string) => ({
      select: () => ({ eq: () => ({ maybeSingle: () => Promise.resolve({ data: conn, error: null }) }) }),
      delete: () => ({ eq: () => (deleted.push(table), Promise.resolve({ error: null })) }),
    }),
  };
  const realFetch = globalThis.fetch;
  globalThis.fetch = () => Promise.resolve(new Response("{}", { status: stravaStatus }));
  try {
    // deno-lint-ignore no-explicit-any
    await handleDeauthorisation(supabase as any, 1);
  } catch (_) {
    // Strava unreachable: nothing may be deleted.
  } finally {
    globalThis.fetch = realFetch;
  }
  return deleted.join();
}

Deno.test("deletes only once Strava refuses the token", async () => {
  const cases: [number, string][] = [
    [401, "munro_matches,strava_activities,strava_connections"],
    [200, ""],
    [500, ""],
  ];
  for (const [status, expected] of cases) {
    const actual = await deletedTables(status);
    if (actual !== expected) throw new Error(`${status}: got "${actual}"`);
  }
});
