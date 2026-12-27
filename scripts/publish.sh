#!/usr/bin/env bash
# Publish the release that is checked out to the package registries. Run from the repository
# root, at a signed release tag, after scripts/release.sh and after pushing the tag.
#
# The package is "@arcstack/homenv" on all three registries.
#
#   scripts/publish.sh npm       the npm registry
#   scripts/publish.sh github    GitHub Packages (the arcstack organization on GitHub; private by default)
#   scripts/publish.sh jsr       JSR (for Deno)
#   scripts/publish.sh all       the three, in that order
#   scripts/publish.sh check     build the packages and show what each would hold; publish nothing
#
# A beta (X.Y.Z-beta.N) goes out under the "beta" tag on npm and GitHub Packages, so
# "npm install @arcstack/homenv" never picks it and "npm install @arcstack/homenv@beta" does. JSR has no tags: there
# a beta is a pre-release version, which a plain "jsr:@arcstack/homenv" does not select.
#
# You sign in yourself, once per registry; this script holds no tokens:
#   npm login
#   npm login --scope=@arcstack --registry=https://npm.pkg.github.com     (a token with write:packages)
#   JSR opens a browser page to approve each publish.
set -euo pipefail
cd "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

what="${1:-}"
case "$what" in npm|github|jsr|all|check) ;; *) die "usage: scripts/publish.sh npm | github | jsr | all | check" ;; esac
command -v npm >/dev/null 2>&1 || die "npm is needed"

v="$(sed -n 's/^HOMENV_VERSION="\(.*\)"/\1/p' bin/homenv)"
for f in package.json jsr.json; do
  grep -q "^  \"version\": \"$v\"" "$f" || die "$f is not at version $v. Cut the release with scripts/release.sh first."
done
tag="latest"; case "$v" in *-beta.*) tag="beta" ;; esac

if [ "$what" != "check" ]; then
  [ -z "$(git status --porcelain)" ] || die "the tree has changes; publish only what a release holds"
  git rev-parse --verify --quiet "refs/tags/v$v" >/dev/null || die "there is no tag v$v. Cut the release with scripts/release.sh first."
  # HEAD may be past the tag, but only in files no package ships.
  git diff --quiet "v$v" -- . ':!scripts' ':!test' ':!docs' ':!.github' \
    || die "files that go into the packages differ from the release v$v. Check it out first: git checkout v$v"
  git -c gpg.ssh.allowedSignersFile=release/allowed_signers verify-tag "v$v" >/dev/null 2>&1 || die "v$v is not signed by a release key"
  ( cd "$(git rev-parse --show-toplevel)" && { sha256sum -c release/SHA256SUMS 2>/dev/null || shasum -a 256 -c release/SHA256SUMS 2>/dev/null; } | grep -v ': OK$' | grep -v '^scripts/\|^test/\|^docs/\|^\.github/' | grep -q . ) \
    && die "files do not match release/SHA256SUMS"
  [ -s release/SHA256SUMS.sig ] || die "release/SHA256SUMS.sig is missing"
fi

work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
# Signing in to GitHub Packages points the whole @arcstack scope at GitHub in your npm settings,
# so each publish names its registry for the scope outright.
NPMJS="--@arcstack:registry=https://registry.npmjs.org"
GHPKG="--@arcstack:registry=https://npm.pkg.github.com"

pack() { # pack DIR -> prints the tarball path; DIR is a copy of what npm would publish
  local tgz
  tgz="$(npm pack --silent --pack-destination "$work" 2>/dev/null | tail -1)"
  [ -n "$tgz" ] && [ -f "$work/$tgz" ] || die "npm pack failed"
  mkdir -p "$1" && tar -xzf "$work/$tgz" -C "$1" --strip-components=1
  printf '%s\n' "$work/$tgz"
}

do_npm() {
  say "npm: @arcstack/homenv@$v (tag: $tag)"
  if [ "$what" = "check" ]; then npm publish --dry-run --tag "$tag" "$NPMJS" 2>&1 | tail -6; return; fi
  npm publish --tag "$tag" --access public "$NPMJS"
}

do_github() {
  say "GitHub Packages: @arcstack/homenv@$v (tag: $tag)"
  if [ "$what" = "check" ]; then npm publish --dry-run --tag "$tag" "$GHPKG" 2>&1 | tail -6; return; fi
  npm publish --tag "$tag" "$GHPKG"
}

do_jsr() {
  say "JSR: @arcstack/homenv@$v"
  # JSR reads every script in a package as a module, and the templates are not modules. So the
  # release goes up as one archive (the npm one) next to the small Deno entry point, which
  # checks the archive against the checksum written here before unpacking it.
  local dir="$work/jsr" tgz sum
  tgz="$(pack "$work/jsr-unpacked")"
  mkdir -p "$dir/deno"
  cp jsr.json LICENSE NOTICE README.md "$dir/" && cp deno/cli.ts "$dir/deno/" && cp "$tgz" "$dir/deno/homenv.tgz"
  if command -v sha256sum >/dev/null 2>&1; then sum="$(sha256sum "$tgz" | cut -d' ' -f1)"; else sum="$(shasum -a 256 "$tgz" | cut -d' ' -f1)"; fi
  {
    echo "// Written by scripts/publish.sh for homenv $v."
    echo ""
    echo "/** The release archive published next to this module, and its SHA-256 checksum. */"
    echo "export const payload: { file: string; sha256: string } = { file: \"homenv.tgz\", sha256: \"$sum\" };"
  } > "$dir/deno/payload.ts"
  local run=(npx --yes jsr publish)
  if command -v deno >/dev/null 2>&1; then run=(deno publish); fi
  if [ "$what" = "check" ]; then ( cd "$dir" && "${run[@]}" --dry-run --allow-dirty ); return; fi
  ( cd "$dir" && "${run[@]}" --allow-dirty )
}

case "$what" in
  npm) do_npm ;;
  github) do_github ;;
  jsr) do_jsr ;;
  all|check) do_npm; do_github; do_jsr ;;
esac
if [ "$what" != "check" ]; then
  say ""
  say "Published. Testers install it with:"
  say "  npm install -g @arcstack/homenv@$tag        or run it once:  npx @arcstack/homenv@$tag doctor"
  say "  deno run -A jsr:@arcstack/homenv@$v doctor"
fi
