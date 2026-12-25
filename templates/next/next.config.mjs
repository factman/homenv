/** @type {import('next').NextConfig} */
const nextConfig = {
  // Produces a small self-contained server for the prod image.
  output: "standalone",
  // homenv ships the project's AGENTS.md and keeps it read-only inside containers, so Next.js
  // must not write its own agent files there.
  agentRules: false,
  experimental: { agentUpgrade: false, agentFeedback: false },
  // In dev the app is also reached by name (myapp-dev.localhost), not only localhost:3000.
  allowedDevOrigins: process.env.ALLOWED_HOST ? [process.env.ALLOWED_HOST] : [],
};

export default nextConfig;
