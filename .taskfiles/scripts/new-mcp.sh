#!/usr/bin/env bash
set -euo pipefail
trap 'echo "new-mcp: FAIL at line $LINENO" >&2' ERR

PROG="new-mcp"
HERE="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib/scaffold.sh
. "$HERE/lib/scaffold.sh"

NAME=""
while [ $# -gt 0 ]; do case "$1" in
  --name) NAME="$2"; shift 2;; *) echo "unknown arg: $1" >&2; exit 2;; esac; done
prompt_missing NAME "MCP server key (kebab-case) [server]: "
NAME="${NAME:-server}"
validate_name "$NAME"

DEST="module/mcps.json"
[ -e "$DEST" ] && { echo "new-mcp: $DEST already exists — edit it by hand (shell JSON-merge is out of scope)" >&2; exit 1; }
mkdir -p module
render "$HERE/templates/mcps.json" > "$DEST"
echo "new-mcp: created $DEST"
