#!/usr/bin/env bash
# homenv installer. Puts homenv in ~/.homenv (or uses the checkout this script sits in)
# and adds it to your PATH.
#
#   From a checkout:   git clone https://github.com/factman/homenv.git ~/.homenv && ~/.homenv/install.sh
#   One line:          curl -fsSL https://raw.githubusercontent.com/factman/homenv/main/install.sh | bash
#                      (works once the repository is public)
#
# Settings (environment variables):
#   HOMENV_HOME        where to install            (default: ~/.homenv)
#   HOMENV_REPO        git address to clone from
#   HOMENV_REF         branch or tag to install    (default: the latest release)
#   HOMENV_BETA        1 = install the latest release counting betas (vX.Y.Z-beta.N)
#   HOMENV_NO_PROFILE  1 = do not touch the shell profile; just print the lines to add
#   HOMENV_NO_COMPLETION  1 = add homenv to the PATH but leave Tab completion out
set -euo pipefail

main() {
REPO="${HOMENV_REPO:-https://github.com/factman/homenv.git}"
REF="${HOMENV_REF:-}"
DEST="${HOMENV_HOME:-$HOME/.homenv}"

say() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "git is needed to install homenv"
fresh=0

# Run from inside a checkout: install that checkout in place instead of cloning again.
self="${BASH_SOURCE[0]:-}"
if [ -n "$self" ] && [ -f "$self" ] && [ -z "${HOMENV_HOME:-}" ]; then
  here="$(cd -P "$(dirname "$self")" && pwd)"
  if [ -x "$here/bin/homenv" ]; then DEST="$here"; fi
fi

if [ -x "$DEST/bin/homenv" ] && [ -d "$DEST/.git" ]; then
  say "Using the homenv checkout at $DEST"
elif [ -e "$DEST" ] && [ -n "$(ls -A "$DEST" 2>/dev/null)" ]; then
  die "$DEST exists and is not a homenv checkout. Move it away or set HOMENV_HOME to another folder."
else
  say "Downloading homenv into $DEST ..."
  fresh=1
  if [ -n "$REF" ]; then
    git clone -q --branch "$REF" "$REPO" "$DEST" || die "could not clone $REPO"
  else
    git clone -q "$REPO" "$DEST" || die "could not clone $REPO"
    # A release is what gets installed; the development line only when there is no release yet.
    want='^v[0-9]+\.[0-9]+\.[0-9]+$'
    [ "${HOMENV_BETA:-0}" != "1" ] || want='^v[0-9]+\.[0-9]+\.[0-9]+(-beta\.[0-9]+)?$'
    latest="$(git -C "$DEST" -c versionsort.suffix=-beta tag --list 'v*' --sort=version:refname | grep -E "$want" | tail -1 || true)"
    if [ -n "$latest" ]; then git -C "$DEST" -c advice.detachedHead=false checkout -q "refs/tags/$latest" || die "could not switch to $latest"; fi
  fi
fi

# Check that what was downloaded is a genuine release. This first download has nothing older to
# compare against, so the key it is checked with comes with it: compare the fingerprint printed
# here with the one in the README if you want to be sure. Later updates are checked against the
# key already on your machine.
if [ "$fresh" -eq 1 ] && [ -x "$DEST/bin/homenv" ] && "$DEST/bin/homenv" help 2>/dev/null | grep -q 'homenv verify'; then
  if "$DEST/bin/homenv" verify >/dev/null 2>&1; then
    say "Checked: $("$DEST/bin/homenv" verify 2>&1 | head -1 | sed 's/^[^a-z]*//')"
    if [ -s "$DEST/release/allowed_signers" ] && command -v ssh-keygen >/dev/null 2>&1; then
      say "Release key: $(grep -v '^#' "$DEST/release/allowed_signers" | head -1 | awk '{ print $(NF-1), $NF }' | ssh-keygen -lf - 2>/dev/null | awk '{ print $2 }')"
    fi
  elif [ -n "$(git -C "$DEST" describe --tags --exact-match HEAD 2>/dev/null || true)" ] && [ -z "$REF" ]; then
    "$DEST/bin/homenv" verify || true
    die "the downloaded release could not be verified, so it was not set up. It is in $DEST; delete that folder."
  fi
fi

line="export PATH=\"$DEST/bin:\$PATH\""
case "$(basename "${SHELL:-sh}")" in
  zsh)  profile="${ZDOTDIR:-$HOME}/.zshrc" ;;
  bash) if [ "$(uname -s)" = "Darwin" ]; then profile="$HOME/.bash_profile"; else profile="$HOME/.bashrc"; fi ;;
  *)    profile="$HOME/.profile" ;;
esac

case ":$PATH:" in
  *":$DEST/bin:"*) say "homenv is already on your PATH." ;;
  *)
    if [ "${HOMENV_NO_PROFILE:-0}" = "1" ]; then
      say "Add this line to your shell profile ($profile):"
      say "  $line"
    elif grep -qF "$DEST/bin" "$profile" 2>/dev/null; then
      say "$profile already adds homenv to your PATH. Open a new terminal to use it."
    else
      printf '\n# homenv\n%s\n' "$line" >> "$profile"
      say "Added homenv to your PATH in $profile. Open a new terminal, or run:"
      say "  $line"
    fi ;;
esac

# Tab completion goes into the same profile, so it works from the first new terminal.
if [ "${HOMENV_NO_PROFILE:-0}" = "1" ] || [ "${HOMENV_NO_COMPLETION:-0}" = "1" ]; then
  say "Tab completion was not set up. Turn it on any time with:  homenv completion install"
else
  PATH="$DEST/bin:$PATH" "$DEST/bin/homenv" completion install || true
fi

say ""
say "Installed $("$DEST/bin/homenv" version)."
say "Next:"
say "  homenv doctor        check that Docker and git are ready"
say "  homenv setup         choose ports, domain names and memory limits"
say "  homenv new myapp     create your first project"
say "  henv ...             the short name: henv up is the same as homenv up"
say "Update later with:  homenv update"
}
main "$@"
