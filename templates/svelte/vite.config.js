import { defineConfig } from "vite";
import { svelte } from "@sveltejs/vite-plugin-svelte";

export default defineConfig({
  plugins: [svelte()],
  // homenv: listen on every interface inside the container and accept the project's hostnames.
  server: { host: "0.0.0.0", port: 3000, strictPort: true, allowedHosts: [process.env.ALLOWED_HOST ?? ".localhost"] },
});
