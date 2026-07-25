#!/usr/bin/env bash
set -euo pipefail
trap 'echo "new-agent: FAIL at line $LINENO" >&2' ERR

PROG="new-agent"
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/scaffold.sh
. "$HERE/lib/scaffold.sh"

NAME=""; DESC=""
while [ $# -gt 0 ]; do case "$1" in
  --name) NAME="$2"; shift 2;; --desc) DESC="$2"; shift 2;;
  *) echo "unknown arg: $1" >&2; exit 2;; esac; done
prompt_missing NAME "Agent name (kebab-case): "
prompt_missing DESC "One-line description: "
if [ -z "$NAME" ] || [ -z "$DESC" ]; then
  echo "new-agent: --name and --desc required" >&2
  exit 2
fi
validate_name "$NAME"
guard_desc "$DESC"

mkdir -p module/agents
DEST="module/agents/$NAME.md"
[ -e "$DEST" ] && { echo "new-agent: $DEST already exists" >&2; exit 1; }
render "$HERE/templates/agent.md" > "$DEST"
echo "new-agent: created $DEST"
