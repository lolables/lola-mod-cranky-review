#!/usr/bin/env bash
set -euo pipefail
trap 'echo "new-skill: FAIL at line $LINENO" >&2' ERR

PROG="new-skill"
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/scaffold.sh
. "$HERE/lib/scaffold.sh"

NAME=""; DESC=""; KIND="auto"
while [ $# -gt 0 ]; do case "$1" in
  --name) NAME="$2"; shift 2;; --desc) DESC="$2"; shift 2;;
  --kind) KIND="$2"; shift 2;; *) echo "unknown arg: $1" >&2; exit 2;; esac; done
prompt_missing NAME "Skill name (kebab-case): "
prompt_missing DESC "One-line description: "
if [ -z "$NAME" ] || [ -z "$DESC" ]; then
  echo "new-skill: --name and --desc required" >&2
  exit 2
fi
validate_name "$NAME"
guard_desc "$DESC"

DEST="module/skills/$NAME"
[ -e "$DEST/SKILL.md" ] && { echo "new-skill: $DEST already exists" >&2; exit 1; }
mkdir -p "$DEST"
case "$KIND" in
  auto)     render "$HERE/templates/skill-auto.SKILL.md" > "$DEST/SKILL.md";;
  explicit) render "$HERE/templates/skill-explicit.SKILL.md" > "$DEST/SKILL.md"
            mkdir -p module/commands
            render "$HERE/templates/command.md" > "module/commands/$NAME.md";;
  *) echo "new-skill: --kind must be auto or explicit" >&2; exit 2;;
esac
echo "new-skill: created $DEST (kind=$KIND)"
