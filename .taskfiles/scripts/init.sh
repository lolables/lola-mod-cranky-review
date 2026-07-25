#!/usr/bin/env bash
set -euo pipefail
trap 'echo "init: FAIL at line $LINENO" >&2' ERR

PROG="init"
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/scaffold.sh
. "$HERE/lib/scaffold.sh"

NAME=""; DESC=""; FORCE=0
while [ $# -gt 0 ]; do case "$1" in
  --name) NAME="$2"; shift 2;; --desc) DESC="$2"; shift 2;;
  -f|--force) FORCE=1; shift;; *) echo "unknown arg: $1" >&2; exit 2;; esac; done
prompt_missing NAME "New module name (kebab-case): "
prompt_missing DESC "One-line description: "
if [ -z "$NAME" ] || [ -z "$DESC" ]; then
  echo "init: --name and --desc required" >&2
  exit 2
fi
validate_name "$NAME"
guard_desc "$DESC"

if [ ! -d module/skills/example ] && [ "$FORCE" -ne 1 ]; then
  echo "init: placeholder 'example' skill is gone — already initialized? use -f to override" >&2
  exit 1
fi
# create the author's skill from the minimal-real scaffold, then drop the placeholder
mkdir -p "module/skills/$NAME"
render "$HERE/templates/skill-auto.SKILL.md" > "module/skills/$NAME/SKILL.md"
rm -rf module/skills/example
# rewrite references to the placeholder name — precisely, not a blanket
# word-boundary replace, so unrelated prose ("for example", "example.com")
# in these files is never touched.
[ -f Taskfile.yml ] && sed -i "s/^  MODULE: example$/  MODULE: $NAME/" Taskfile.yml
for f in module/AGENTS.md README.md; do
  [ -f "$f" ] && sed -i "s|\`example\`|\`$NAME\`|g" "$f"
done
echo "init: '$NAME' is ready. Next: task new:* to add components, then task check."
