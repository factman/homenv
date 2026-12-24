import assert from "node:assert/strict";
import { test } from "node:test";
import { app } from "./server.js";

test("serves the page and a fragment", async () => {
  const server = app.listen(0);
  const base = `http://127.0.0.1:${server.address().port}`;
  try {
    const page = await fetch(base + "/");
    assert.equal(page.status, 200);
    assert.match(await page.text(), /hx-post/);
    const fragment = await fetch(base + "/clicked", { method: "POST" });
    assert.match(await fragment.text(), /Count is 1/);
  } finally {
    server.close();
  }
});
