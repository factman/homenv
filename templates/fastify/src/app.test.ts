import { test } from "node:test";
import assert from "node:assert/strict";
import { buildApp } from "./app.ts";

test("GET /health answers ok", async () => {
  const app = buildApp(false);
  const res = await app.inject({ method: "GET", url: "/health" });
  assert.equal(res.statusCode, 200);
  assert.equal(res.json().ok, true);
  await app.close();
});
