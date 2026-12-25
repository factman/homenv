// An API route: app/api/health/route.js answers GET /api/health.
export const dynamic = "force-dynamic";

export function GET() {
  return Response.json({ ok: true, env: process.env.APP_ENV ?? "dev" });
}
