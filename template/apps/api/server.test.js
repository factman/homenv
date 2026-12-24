import { test } from "node:test";
import assert from "node:assert/strict";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { openDb, recordVisit } from "./server.js";

test("visits are counted and stored", () => {
  const db = openDb(mkdtempSync(join(tmpdir(), "api-")));
  assert.equal(recordVisit(db), 1);
  assert.equal(recordVisit(db), 2);
});
