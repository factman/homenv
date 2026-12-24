import { test } from "node:test";
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { handle } from "./server.js";

test("GET /health answers ok", async () => {
  const server = createServer(handle).listen(0);
  const { port } = server.address();
  const res = await fetch(`http://127.0.0.1:${port}/health`);
  assert.equal(res.status, 200);
  assert.equal((await res.json()).ok, true);
  server.close();
});
