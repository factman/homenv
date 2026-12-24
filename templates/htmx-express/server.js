import express from "express";
import { fileURLToPath } from "node:url";

const env = process.env.APP_ENV ?? "dev";
const file = (path) => fileURLToPath(new URL(path, import.meta.url));
let count = 0;

export const app = express();

app.get("/health", (req, res) => res.json({ ok: true, env }));
app.get("/htmx.js", (req, res) => res.sendFile(file("./node_modules/htmx.org/dist/htmx.min.js")));
app.get("/", (req, res) => res.sendFile(file("./views/index.html")));
app.post("/clicked", (req, res) => {
  count += 1;
  // htmx swaps this fragment in place of the button that was clicked.
  res.send(`<button type="button" hx-post="/clicked" hx-swap="outerHTML">Count is ${count}</button>`);
});

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const port = Number(process.env.PORT ?? 3000);
  app.listen(port, "0.0.0.0", () => console.log(`__PROJECT__ (${env}) listening on ${port}`));
}
