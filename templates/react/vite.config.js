import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  // homenv: listen on every interface inside the container and accept the project's hostnames.
  server: { host: "0.0.0.0", port: 3000, strictPort: true, allowedHosts: [process.env.ALLOWED_HOST ?? ".localhost"] },
});
