const env = Deno.env.get("APP_ENV") ?? "dev";

export function handler(req: Request): Response {
  const { pathname } = new URL(req.url);
  if (pathname === "/health") return Response.json({ ok: true, env });
  return Response.json({ service: "__PROJECT__", env, path: pathname });
}

if (import.meta.main) {
  Deno.serve({ port: Number(Deno.env.get("PORT") ?? 3000), hostname: "0.0.0.0" }, handler);
}
