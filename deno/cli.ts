// homenv for Deno. homenv itself is a bash program; this module fetches the archive of the
// matching release from JSR, checks it against the checksum published with this module,
// unpacks it into a cache folder, and runs it. "homenv verify" then checks the unpacked copy
// against the release's signed checksum list.
//
//   deno run -A jsr:@arcstack/homenv@VERSION doctor
//   deno install -g -A -n homenv jsr:@arcstack/homenv@VERSION

import { payload } from "./payload.ts";

function fail(message: string): never {
  console.error(`error: ${message}`);
  Deno.exit(1);
}

async function sha256(data: Uint8Array): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", data as BufferSource);
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
}

function cacheFolder(version: string): string {
  const base = Deno.env.get("HOMENV_JSR_CACHE") ??
    (Deno.env.get("XDG_CACHE_HOME") ?? `${Deno.env.get("HOME") ?? fail("HOME is not set")}/.cache`);
  return `${base}/homenv/jsr/${version}`;
}

async function download(url: URL): Promise<Uint8Array> {
  const response = await fetch(url);
  if (!response.ok) throw new Error(`${url.pathname}: ${response.status} ${response.statusText}`);
  return new Uint8Array(await response.arrayBuffer());
}

/** Fetch this release's archive, check it, and unpack it into `dest`. */
async function install(base: URL, dest: string): Promise<void> {
  if (!payload.file || !payload.sha256) fail("this copy of the module names no release archive");
  const staging = `${dest}.tmp-${Deno.pid}`;
  console.error(`homenv: fetching this version into ${dest} (first run only)`);
  try {
    const data = await download(new URL(payload.file, base));
    if (await sha256(data) !== payload.sha256) throw new Error("the archive does not match its published checksum");
    await Deno.remove(staging, { recursive: true }).catch(() => {});
    await Deno.mkdir(staging, { recursive: true });
    const archive = `${staging}.tgz`;
    await Deno.writeFile(archive, data, { mode: 0o600 });
    const tar = await new Deno.Command("tar", {
      args: ["-xzf", archive, "-C", staging, "--strip-components=1"],
      stdin: "null",
      stdout: "null",
      stderr: "inherit",
    }).output();
    await Deno.remove(archive).catch(() => {});
    if (!tar.success) throw new Error("tar could not unpack the archive");
    if (!(await exists(`${staging}/bin/homenv`))) throw new Error("the archive holds no bin/homenv");
    await Deno.rename(staging, dest);
  } catch (error) {
    await Deno.remove(staging, { recursive: true }).catch(() => {});
    await Deno.remove(`${staging}.tgz`).catch(() => {});
    // Another run may have finished the same download first.
    if (await exists(`${dest}/bin/homenv`)) return;
    fail(`could not fetch homenv: ${error instanceof Error ? error.message : error}`);
  }
}

async function exists(path: string): Promise<boolean> {
  return await Deno.stat(path).then(() => true, () => false);
}

/** The folder homenv runs from: this checkout, or the cached copy of this module's release. */
async function root(): Promise<string> {
  const here = new URL(import.meta.url);
  if (here.protocol === "file:") return new URL("..", here).pathname.replace(/\/$/, "");
  const match = /\/@[^/]+\/[^/]+\/([^/]+)\/deno\/cli\.ts$/.exec(here.pathname);
  if (!match) fail(`cannot tell which release this is from ${here.href}`);
  const dest = cacheFolder(decodeURIComponent(match[1]));
  if (!(await exists(`${dest}/bin/homenv`))) await install(new URL(".", here), dest);
  return dest;
}

/** Run homenv with these arguments and return its exit status. */
export async function homenv(args: string[]): Promise<number> {
  if (Deno.build.os === "windows") fail("homenv runs on macOS and Linux (on Windows, inside WSL)");
  const dir = await root();
  const child = new Deno.Command("bash", {
    args: [`${dir}/bin/homenv`, ...args],
    stdin: "inherit",
    stdout: "inherit",
    stderr: "inherit",
  }).spawn();
  // Ctrl-C reaches homenv directly; this process waits for it to finish.
  for (const signal of ["SIGINT", "SIGTERM"] as const) Deno.addSignalListener(signal, () => {});
  return (await child.status).code;
}

if (import.meta.main) Deno.exit(await homenv(Deno.args));
