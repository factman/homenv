// Placeholder page. It calls the API over the private project network on the server side.
export const dynamic = "force-dynamic";

async function getApi() {
  try {
    const res = await fetch(process.env.API_INTERNAL_URL, { cache: "no-store" });
    return await res.json();
  } catch (err) {
    return { error: String(err) };
  }
}

export default async function Home() {
  const api = await getApi();
  return (
    <main>
      <h1>__PROJECT__</h1>
      <p>
        Environment: <strong>{process.env.APP_ENV}</strong>
      </p>
      <p>API says:</p>
      <pre>{JSON.stringify(api, null, 2)}</pre>
      <p>
        Public API URL: <a href={process.env.NEXT_PUBLIC_API_URL}>{process.env.NEXT_PUBLIC_API_URL}</a>
      </p>
    </main>
  );
}
