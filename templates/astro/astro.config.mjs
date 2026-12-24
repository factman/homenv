import { defineConfig } from "astro/config";

export default defineConfig({
  // homenv: listen on every interface inside the container and accept the project's hostnames.
  server: { host: true, port: 3000 },
  vite: { server: { allowedHosts: [process.env.ALLOWED_HOST ?? ".localhost"] } },
});
