import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";

const env = process.env.APP_ENV ?? "dev";
const file = (path) => fileURLToPath(new URL(path, import.meta.url));
let count = 0;

export const app = createServer(async (req, res) => {
  const send = (status, type, body) => {
    res.writeHead(status, { "Content-Type": type });
    res.end(body);
  };
  try {
    if (req.url === "/health") return send(200, "application/json", JSON.stringify({ ok: true, env }));
    if (req.url === "/htmx.js") return send(200, "text/javascript", await readFile(file("./node_modules/htmx.org/dist/htmx.min.js")));
    if (req.url === "/" && req.method === "GET") return send(200, "text/html", await readFile(file("./views/index.html")));
    if (req.url === "/clicked" && req.method === "POST") {
      count += 1;
      // htmx swaps this fragment in place of the button that was clicked.
      return send(200, "text/html", `<button type="button" hx-post="/clicked" hx-swap="outerHTML">Count is ${count}</button>`);
    }
    send(404, "text/plain", "Not found");
  } catch (err) {
    console.error(err);
    send(500, "text/plain", "Server error");
  }
});

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const port = Number(process.env.PORT ?? 3000);
  app.listen(port, "0.0.0.0", () => console.log(`__PROJECT__ (${env}) listening on ${port}`));
}
