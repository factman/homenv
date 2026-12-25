// Placeholder page, rendered on the server for every request so it shows the live environment.
export const dynamic = "force-dynamic";

export default function Home() {
  return (
    <main>
      <h1>__PROJECT__</h1>
      <p>
        Environment: <strong>{process.env.APP_ENV}</strong>
      </p>
      <p>
        Edit <code>app/page.js</code> and save: the page reloads.
      </p>
      <p>
        An API route answers at <a href="/api/health">/api/health</a>.
      </p>
    </main>
  );
}
