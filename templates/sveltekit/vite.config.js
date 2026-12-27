import adapter from "@sveltejs/adapter-node";
import { sveltekit } from "@sveltejs/kit/vite";
import { defineConfig } from "vite";

export default defineConfig({
  plugins: [sveltekit({ adapter: adapter() })],
  // homenv: listen on every interface inside the container and accept the project's hostnames.
  server: { host: "0.0.0.0", port: 3000, strictPort: true, allowedHosts: [process.env.ALLOWED_HOST ?? ".localhost"] },
});
