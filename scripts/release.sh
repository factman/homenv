#!/usr/bin/env bash
# Cut a signed homenv release. Run from the repository root, on main, with a clean tree.
#
#   scripts/release.sh 0.8.0     bump the version, write and sign checksums, commit, create a signed tag
#   scripts/release.sh 0.9.0-beta.1   the same for a beta
#   scripts/release.sh sums      only rewrite release/SHA256SUMS for the files as they are now
#   scripts/release.sh notes 0.8.0   print that version's section of CHANGELOG.md
#
# The tag is signed with your SSH key: the one in git's user.signingkey, or HOMENV_SIGNING_KEY.
# Its public half must be listed in release/allowed_signers. Nothing is pushed; the last lines
# say what to push. Signing asks for the key's passphrase (twice: the checksum list, then the
# tag), so run it in your own terminal.
set -euo pipefail
cd "$(cd -P "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$@"; else shasum -a 256 "$@"; fi; }

write_sums() {
  # Every tracked file except the list itself, in a fixed order.
  git ls-files -z | LC_ALL=C sort -z | while IFS= read -r -d '' f; do
    case "$f" in release/SHA256SUMS|release/SHA256SUMS.sig|docs/_data/release.yml) continue ;; esac
    [ -f "$f" ] && sha "$f"
  done > release/SHA256SUMS
}

# The docs site shows this file on its Release page. It holds the checksum of the list, so it
# cannot be in the list itself.
write_release_data() {
  mkdir -p docs/_data
  {
    echo "# Written by scripts/release.sh. Do not edit by hand."
    echo "version: \"$1\""
    echo "tag: \"v$1\""
    echo "date: \"$(date +%Y-%m-%d)\""
    echo "files: $(wc -l < release/SHA256SUMS | tr -d ' ')"
    echo "sums_sha256: \"$(sha release/SHA256SUMS | cut -d' ' -f1)\""
    echo "homenv_sha256: \"$(sha bin/homenv | cut -d' ' -f1)\""
    echo "install_sha256: \"$(sha install.sh | cut -d' ' -f1)\""
  } > docs/_data/release.yml
}

notes() {
  awk -v v="$1" '$1 == "##" { on = ($2 == v); next } on' CHANGELOG.md | sed -e '/./,$!d'
}

if [ "${1:-}" = "notes" ] && [ $# -eq 2 ]; then
  n="${2#v}"
  grep -q "^## $n\( \|$\)" CHANGELOG.md || die "CHANGELOG.md has no '## $n' section"
  notes "$n"; exit 0
fi
[ $# -eq 1 ] || die "usage: scripts/release.sh VERSION | sums | notes VERSION"
if [ "$1" = "sums" ]; then write_sums; echo "Wrote release/SHA256SUMS ($(wc -l < release/SHA256SUMS | tr -d ' ') files)."; exit 0; fi

v="${1#v}"
printf '%s' "$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+(-beta\.[0-9]+)?$' || die "a version looks like 0.8.0 or 0.9.0-beta.1"
[ "$(git symbolic-ref --short HEAD)" = "main" ] || die "releases are cut from main"
[ -z "$(git status --porcelain)" ] || die "commit or discard your changes first"
git rev-parse --verify --quiet "refs/tags/v$v" >/dev/null && die "v$v already exists"
grep -q "^## $v\( \|$\)" CHANGELOG.md || die "CHANGELOG.md has no '## $v' section. Rename '## Unreleased' to '## $v - $(date +%Y-%m-%d)' first."
# git expands a leading ~ in this setting itself; ssh-keygen needs the real path.
key="${HOMENV_SIGNING_KEY:-$(git config --type=path user.signingkey || true)}"
case "$key" in "~/"*) key="$HOME/${key#\~/}" ;; esac
[ -n "$key" ] || die "no signing key. Set it once with: git config user.signingkey ~/.ssh/YOUR_KEY"
[ -f "$key" ] || die "the signing key $key does not exist"
command -v ssh-keygen >/dev/null 2>&1 || die "ssh-keygen is needed to sign"
if [ ! -t 0 ] && ! ssh-keygen -y -P "" -f "$key" >/dev/null 2>&1; then
  die "signing asks for the key's passphrase, so run this in your own terminal: scripts/release.sh $v"
fi
if [ "${HOMENV_RELEASE_SKIP_TESTS:-0}" != "1" ]; then test/run.sh >/dev/null || die "the tests fail; fix them first (test/run.sh)"; fi

sed -i.bak "s/^HOMENV_VERSION=\".*\"/HOMENV_VERSION=\"$v\"/" bin/homenv && rm -f bin/homenv.bak
for f in .claude-plugin/plugin.json package.json jsr.json; do
  sed -i.bak "s/^  \"version\": \".*\"/  \"version\": \"$v\"/" "$f" && rm -f "$f.bak"
  grep -q "^  \"version\": \"$v\"" "$f" || die "could not set the version in $f"
done
write_sums
write_release_data "$v"
# Packages from npm and JSR carry no git tag, so the checksum list is signed as a file too.
rm -f release/SHA256SUMS.sig
undo() { rm -f release/SHA256SUMS.sig; git checkout -q -- . ; }
echo "Signing the checksum list (the first of two passphrase prompts)..."
ssh-keygen -Y sign -f "$key" -n file release/SHA256SUMS >/dev/null \
  || { undo; die "could not sign release/SHA256SUMS (ssh-keygen's message is above). Nothing was committed."; }
ssh-keygen -Y verify -f release/allowed_signers -I "$(grep -v '^#' release/allowed_signers | awk 'NF { print $1; exit }')" -n file \
  -s release/SHA256SUMS.sig < release/SHA256SUMS >/dev/null 2>&1 \
  || { undo; die "the checksum list was signed with a key that is not in release/allowed_signers. Nothing was committed."; }
git add -A
git commit -q -m "Release $v"
publish_lines() {
  echo "  git push origin main"
  echo "  git push origin v$v"
  pre=""; case "$v" in *-beta.*) pre=" --prerelease" ;; esac
  echo "  scripts/release.sh notes $v | gh release create v$v --verify-tag$pre --title \"homenv $v\" --notes-file -"
  echo "  scripts/publish.sh all      (npm, GitHub Packages and JSR; see docs/guides/developing.md)"
}
git -c gpg.format=ssh -c user.signingkey="$key" tag -s "v$v" -m "homenv $v"
git -c gpg.ssh.allowedSignersFile=release/allowed_signers verify-tag "v$v" >/dev/null 2>&1 \
  || { git tag -d "v$v" >/dev/null; die "the tag was signed with a key that is not in release/allowed_signers. The tag was removed; the commit is kept."; }
echo "Release $v is committed and signed. Publish it with:"
publish_lines
