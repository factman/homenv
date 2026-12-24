export default defineEventHandler(() => ({ ok: true, env: process.env.APP_ENV ?? "dev" }));
