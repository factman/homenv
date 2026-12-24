import Fastify from "fastify";
import type { FastifyInstance } from "fastify";

export const env: string = process.env.APP_ENV ?? "dev";

export function buildApp(logger = true): FastifyInstance {
  const app = Fastify({ logger });
  app.get("/health", async () => ({ ok: true, env }));
  app.get("/", async () => ({ service: "__PROJECT__", env }));
  return app;
}
