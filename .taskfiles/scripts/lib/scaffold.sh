#!/usr/bin/env bash
# Shared helpers for .taskfiles/scripts/new-skill.sh, new-agent.sh, new-mcp.sh, init.sh.
# Sourced, not executed: callers set PROG, NAME, DESC before calling these.

validate_name() {
  local candidate="$1"
  case "$candidate" in
    *[!a-z0-9-]*) echo "$PROG: name must be kebab-case" >&2; exit 2;;
  esac
}

guard_desc() {
  local candidate="$1"
  case "$candidate" in
    */*) echo "$PROG: --desc must be a single line without '/'" >&2; exit 2;;
  esac
  case "$candidate" in
    *$'\n'*) echo "$PROG: --desc must be a single line without '/'" >&2; exit 2;;
  esac
}

render() {
  local name_escaped desc_escaped
  name_escaped=$(printf '%s' "$NAME" | sed -e 's/[&\\]/\\&/g')
  desc_escaped=$(printf '%s' "${DESC:-}" | sed -e 's/[&\\]/\\&/g')
  sed -e "s/@@NAME@@/$name_escaped/g" -e "s/@@DESC@@/$desc_escaped/g" "$1"
}

# prompt_missing VARNAME "Prompt text: "
# If the named variable is empty, read a value into it interactively. Safe when
# there is no input (EOF / non-interactive): the `|| true` leaves the variable
# empty instead of hanging or tripping `set -e`, so the caller's own required
# check can report the error. The prompt text is only shown on a terminal.
prompt_missing() {
  local -n __pm_ref="$1"
  if [ -z "${__pm_ref:-}" ]; then
    read -rp "$2" __pm_ref || true
  fi
}
