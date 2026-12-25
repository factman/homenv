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
#   HOMENV_NO_PROFILE  1 = do not touch the shell profile; just print the lines to add
#   HOMENV_NO_COMPLETION  1 = add homenv to the PATH but leave Tab completion out
set -euo pipefail

REPO="${HOMENV_REPO:-https://github.com/factman/homenv.git}"
REF="${HOMENV_REF:-}"
DEST="${HOMENV_HOME:-$HOME/.homenv}"

say() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "git is needed to install homenv"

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
  if [ -n "$REF" ]; then
    git clone -q --branch "$REF" "$REPO" "$DEST" || die "could not clone $REPO"
  else
    git clone -q "$REPO" "$DEST" || die "could not clone $REPO"
    # A release is what gets installed; the development line only when there is no release yet.
    latest="$(git -C "$DEST" tag --list 'v*' --sort=version:refname | tail -1)"
    if [ -n "$latest" ]; then git -C "$DEST" -c advice.detachedHead=false checkout -q "refs/tags/$latest" || die "could not switch to $latest"; fi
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
