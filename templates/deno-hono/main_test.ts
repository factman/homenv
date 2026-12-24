import { app } from "./main.ts";

Deno.test("GET /health answers ok", async () => {
  const res = await app.request("/health");
  if (res.status !== 200) throw new Error(`status ${res.status}`);
  if ((await res.json()).ok !== true) throw new Error("not ok");
});
