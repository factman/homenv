import { Hono } from "hono";

const env = Deno.env.get("APP_ENV") ?? "dev";

export const app = new Hono();
app.get("/health", (c) => c.json({ ok: true, env }));
app.get("/", (c) => c.json({ service: "__PROJECT__", env }));

if (import.meta.main) {
  Deno.serve({ port: Number(Deno.env.get("PORT") ?? 3000), hostname: "0.0.0.0" }, app.fetch);
}
