import type { IncomingMessage, ServerResponse } from "node:http";

export const env: string = process.env.APP_ENV ?? "dev";

export function handle(req: IncomingMessage, res: ServerResponse): void {
  const body = req.url === "/health" ? { ok: true, env } : { service: "__PROJECT__", env, path: req.url };
  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
}
