import { createServer } from "node:http";
import { pathToFileURL } from "node:url";

const env = process.env.APP_ENV ?? "dev";

export function handle(req, res) {
  const body = req.url === "/health" ? { ok: true, env } : { service: "__PROJECT__", env, path: req.url };
  res.writeHead(200, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const port = Number(process.env.PORT ?? 3000);
  createServer(handle).listen(port, "0.0.0.0", () => console.log(`listening on ${port} (${env})`));
}
