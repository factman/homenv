export default defineNuxtConfig({
  compatibilityDate: "2025-07-15",
  telemetry: false,
  // homenv: accept the project's hostnames in dev.
  vite: { server: { allowedHosts: [process.env.ALLOWED_HOST ?? ".localhost"] } },
});
