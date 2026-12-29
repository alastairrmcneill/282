import { redact } from "./redact.ts";

Deno.test("masks credentials at any depth and keeps ids", () => {
  const out = redact({
    user_id: "u1",
    access_token: "a-secret",
    nested: [{ refresh_token: "r-secret", athlete: { id: 7 } }],
    token_expires_at: "2026-01-01",
  });
  if (out.includes("-secret")) throw new Error(out);
  for (const kept of ['"u1"', '"id":7', "2026-01-01"]) {
    if (!out.includes(kept)) throw new Error(`missing ${kept}: ${out}`);
  }
});
