import { test } from "node:test";
import assert from "node:assert/strict";
import { AppService } from "./app.service";

test("info names the service", () => {
  assert.equal(new AppService().info().service, "__PROJECT__");
});
