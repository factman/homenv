import express from "express";
import type { Express } from "express";

export const env: string = process.env.APP_ENV ?? "dev";

export function createApp(): Express {
  const app = express();
  app.use(express.json());
  app.get("/health", (_req, res) => {
    res.json({ ok: true, env });
  });
  app.get("/", (_req, res) => {
    res.json({ service: "__PROJECT__", env });
  });
  return app;
}
