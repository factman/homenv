// Which archive the Deno entry point fetches. In the repository this is a placeholder:
// scripts/publish.sh writes the real name and checksum into the copy it publishes to JSR.

/** The release archive published next to this module, and its SHA-256 checksum. */
export const payload: { file: string; sha256: string } = { file: "", sha256: "" };
