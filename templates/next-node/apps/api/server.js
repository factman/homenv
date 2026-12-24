// Placeholder API with no dependencies. It keeps a visit counter in SQLite to show
// that data lands in .homenv/data/<env>/api on your disk. Replace it with your own.
import { createServer } from "node:http";
import { mkdirSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { pathToFileURL } from "node:url";

export function openDb(dir) {
  mkdirSync(dir, { recursive: true });
  const db = new DatabaseSync(`${dir}/app.sqlite`);
  db.exec("CREATE TABLE IF NOT EXISTS visits (id INTEGER PRIMARY KEY, at TEXT NOT NULL)");
  return db;
}

export function recordVisit(db) {
  db.prepare("INSERT INTO visits (at) VALUES (?)").run(new Date().toISOString());
  return db.prepare("SELECT COUNT(*) AS n FROM visits").get().n;
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const env = process.env.APP_ENV ?? "dev";
  const db = openDb(process.env.DATA_DIR ?? "./data");
  const port = Number(process.env.PORT ?? 4000);

  createServer((req, res) => {
    // WEB_ORIGINS lists every address the web app answers on (localhost port and domain name).
    const allowed = (process.env.WEB_ORIGINS ?? "").split(",").filter(Boolean);
    const origin = req.headers.origin;
    if (allowed.length === 0) res.setHeader("Access-Control-Allow-Origin", "*");
    else if (allowed.includes(origin)) res.setHeader("Access-Control-Allow-Origin", origin);
    res.setHeader("Vary", "Origin");
    if (req.url === "/health") {
      res.writeHead(200, { "Content-Type": "application/json" });
      return res.end(JSON.stringify({ ok: true, env }));
    }
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ service: "api", env, visits: recordVisit(db) }));
  }).listen(port, "0.0.0.0", () => console.log(`api (${env}) listening on ${port}`));
}
