#!/usr/bin/env bash
set -euo pipefail
trap 'echo "lint-structure: FAIL at line $LINENO" >&2' ERR

MODULE_ROOT="."
while [ $# -gt 0 ]; do
  case "$1" in
    --module) MODULE_ROOT="$2"; shift 2;;
    *) echo "unknown arg: $1" >&2; exit 2;;
  esac
done
M="$MODULE_ROOT/module"
fail() { echo "STRUCTURE ERROR: $*" >&2; FAILED=1; }
FAILED=0

[ -d "$M" ] || { echo "STRUCTURE ERROR: no module/ dir" >&2; exit 1; }

# 1. at least one installable component
have=0
for c in "$M"/skills/*/SKILL.md "$M"/commands/*.md "$M"/agents/*.md "$M/mcps.json" "$M/AGENTS.md"; do
  [ -e "$c" ] && have=1
done
[ "$have" -eq 1 ] || fail "module/ has no installable component"

# 2. skills: frontmatter + description
for s in "$M"/skills/*/SKILL.md; do
  [ -e "$s" ] || continue
  if [ "$(head -1 "$s")" != "---" ]; then
    fail "$s: missing --- frontmatter"
  fi
  if ! grep -q '^description:' "$s"; then
    fail "$s: missing description"
  fi
done

# 3. agents: frontmatter + description
for a in "$M"/agents/*.md; do
  [ -e "$a" ] || continue
  if [ "$(head -1 "$a")" != "---" ]; then
    fail "$a: missing --- frontmatter"
  fi
  if ! grep -q '^description:' "$a"; then
    fail "$a: missing description"
  fi
done

# 4. AGENTS.md non-empty
if [ -e "$M/AGENTS.md" ]; then
  [ -s "$M/AGENTS.md" ] || fail "module/AGENTS.md is empty"
fi

# 5. explicit skills need a command wrapper, and wrappers need a skill
for s in "$M"/skills/*/SKILL.md; do
  [ -e "$s" ] || continue
  name="$(basename "$(dirname "$s")")"
  if grep -qi '^description:.*DO NOT AUTO-INVOKE' "$s"; then
    [ -e "$M/commands/$name.md" ] || fail "$s: explicit skill has no command wrapper module/commands/$name.md"
  fi
done
for cmd in "$M"/commands/*.md; do
  [ -e "$cmd" ] || continue
  name="$(basename "$cmd" .md)"
  [ -e "$M/skills/$name/SKILL.md" ] || fail "$cmd: command wrapper names no existing skill"
done

# 6. mcps.json validity
if [ -e "$M/mcps.json" ]; then
  if command -v jq >/dev/null 2>&1; then
    jq -e '.mcpServers' "$M/mcps.json" >/dev/null || fail "mcps.json: missing mcpServers root"
    ! jq -e '.mcpServers[] | select(.type=="remote")' "$M/mcps.json" >/dev/null 2>&1 || fail "mcps.json: type:remote is invalid (use http/sse)"
  else
    echo "lint-structure: jq not found; skipping mcps.json content check" >&2
  fi
fi

[ "$FAILED" -eq 0 ] || { echo "lint-structure: FAILED" >&2; exit 1; }
echo "lint-structure: OK"
