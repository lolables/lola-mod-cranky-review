#!/usr/bin/env bash
set -euo pipefail
trap 'echo "verify: FAIL at line $LINENO" >&2' ERR

NAME=""; SCOPE="user"; SRC="."
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="$2"; shift 2;;
    --scope) SCOPE="$2"; shift 2;;
    --module) SRC="$2"; shift 2;;
    *) echo "unknown arg: $1" >&2; exit 2;;
  esac
done
[ -n "$NAME" ] || { echo "verify: --name required" >&2; exit 2; }
command -v lola >/dev/null 2>&1 || { echo "verify: lola not on PATH" >&2; exit 2; }

SANDBOX="$(mktemp -d)"
cleanup() { rm -rf "$SANDBOX"; }
trap 'cleanup' EXIT
export HOME="$SANDBOX/home" LOLA_HOME="$SANDBOX/lola"
mkdir -p "$HOME" "$LOLA_HOME"

# Install from a temp copy so a project-scope install never touches the repo.
WORK="$SANDBOX/work"
mkdir -p "$WORK"
cp -R "$SRC/module" "$WORK/module"
cd "$WORK"

lola mod add -n "$NAME" ./
lola install "$NAME" -a claude-code --scope "$SCOPE" -f

case "$SCOPE" in
  user)    ASSERT="$HOME/.claude/skills/$NAME/SKILL.md";;
  project) ASSERT="$WORK/.claude/skills/$NAME/SKILL.md";;
  *) echo "verify: unknown scope $SCOPE" >&2; exit 2;;
esac

if [ -e "$ASSERT" ]; then
  echo "verify: OK ($NAME @ $SCOPE) → $ASSERT"
else
  echo "verify: MISSING expected install artifact: $ASSERT" >&2
  find "$HOME" "$WORK" -type f 2>/dev/null >&2
  exit 1
fi
