#!/usr/bin/env bash
# Cut a signed homenv release. Run from the repository root, on main, with a clean tree.
#
#   scripts/release.sh 0.8.0     bump the version, write checksums, commit, create a signed tag
#   scripts/release.sh sums      only rewrite release/SHA256SUMS for the files as they are now
#
# The tag is signed with your SSH key: the one in git's user.signingkey, or HOMENV_SIGNING_KEY.
# Its public half must be listed in release/allowed_signers. Nothing is pushed; the last lines
# say what to push.
set -euo pipefail
cd "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }

write_sums() {
  # Every tracked file except the list itself, in a fixed order.
  git ls-files -z | LC_ALL=C sort -z | while IFS= read -r -d '' f; do
    case "$f" in release/SHA256SUMS) continue ;; esac
    [ -f "$f" ] && sha "$f"
  done > release/SHA256SUMS
}

[ $# -eq 1 ] || die "usage: scripts/release.sh VERSION | sums"
if [ "$1" = "sums" ]; then write_sums; echo "Wrote release/SHA256SUMS ($(wc -l < release/SHA256SUMS | tr -d ' ') files)."; exit 0; fi

v="${1#v}"
printf '%s' "$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || die "a version looks like 0.8.0"
[ "$(git symbolic-ref --short HEAD)" = "main" ] || die "releases are cut from main"
[ -z "$(git status --porcelain)" ] || die "commit or discard your changes first"
git rev-parse --verify --quiet "refs/tags/v$v" >/dev/null && die "v$v already exists"
grep -q "^## $v" CHANGELOG.md || die "CHANGELOG.md has no '## $v' section. Rename '## Unreleased' to '## $v - $(date +%Y-%m-%d)' first."
key="${HOMENV_SIGNING_KEY:-$(git config user.signingkey || true)}"
[ -n "$key" ] || die "no signing key. Set it once with: git config user.signingkey ~/.ssh/YOUR_KEY"
command -v ssh-keygen >/dev/null 2>&1 || die "ssh-keygen is needed to sign"
if [ "${HOMENV_RELEASE_SKIP_TESTS:-0}" != "1" ]; then test/run.sh >/dev/null || die "the tests fail; fix them first (test/run.sh)"; fi

sed -i.bak "s/^HOMENV_VERSION=\".*\"/HOMENV_VERSION=\"$v\"/" bin/homenv && rm -f bin/homenv.bak
sed -i.bak "s/\"version\": \".*\"/\"version\": \"$v\"/" .claude-plugin/plugin.json && rm -f .claude-plugin/plugin.json.bak
write_sums
git add -A
git commit -q -m "Release $v"
git -c gpg.format=ssh -c user.signingkey="$key" tag -s "v$v" -m "homenv $v"
git -c gpg.ssh.allowedSignersFile=release/allowed_signers verify-tag "v$v" >/dev/null 2>&1 \
  || { git tag -d "v$v" >/dev/null; die "the tag was signed with a key that is not in release/allowed_signers. The tag was removed; the commit is kept."; }
echo "Release $v is committed and signed. Publish it with:"
echo "  git push origin main"
echo "  git push origin v$v"
