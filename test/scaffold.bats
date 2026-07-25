setup() {
  REPO="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  TMP="$(mktemp -d)"; cp -R "$REPO/.taskfiles/scripts" "$REPO/module" "$TMP/"
  # This repo has graduated, so module/ no longer ships the placeholder `example`
  # skill that `init` renames. Re-provision it in the temp copy so the scaffold
  # scripts still receive the input they were written for.
  mkdir -p "$TMP/module/skills/example"
  printf -- '---\nname: example\ndescription: Use when authoring from the template.\n---\n\nPlaceholder skill body.\n' \
    > "$TMP/module/skills/example/SKILL.md"
}
teardown() { rm -rf "$TMP"; }

@test "new:skill auto creates a lint-clean skill" {
  ( cd "$TMP" && bash scripts/new-skill.sh --name greeter --desc "Use when greeting." --kind auto )
  [ -f "$TMP/module/skills/greeter/SKILL.md" ]
  run "$REPO/.taskfiles/scripts/lint-structure.sh" --module "$TMP"
  [ "$status" -eq 0 ]
}
@test "new:skill explicit also creates the command wrapper" {
  ( cd "$TMP" && bash scripts/new-skill.sh --name doer --desc "does a thing" --kind explicit )
  [ -f "$TMP/module/skills/doer/SKILL.md" ]
  [ -f "$TMP/module/commands/doer.md" ]
  run "$REPO/.taskfiles/scripts/lint-structure.sh" --module "$TMP"
  [ "$status" -eq 0 ]
}
@test "new:agent creates a lint-clean agent" {
  ( cd "$TMP" && bash scripts/new-agent.sh --name checker --desc "Reviews things." )
  [ -f "$TMP/module/agents/checker.md" ]
  run "$REPO/.taskfiles/scripts/lint-structure.sh" --module "$TMP"
  [ "$status" -eq 0 ]
}
@test "new:mcp creates mcps.json when absent and refuses when present" {
  ( cd "$TMP" && bash scripts/new-mcp.sh --name db )
  [ -f "$TMP/module/mcps.json" ]
  run bash -c "cd '$TMP' && bash scripts/new-mcp.sh --name db"
  [ "$status" -ne 0 ]
}
@test "init renames example and rewrites references" {
  ( cd "$TMP" && bash scripts/init.sh --name mymod --desc "My module." )
  [ -d "$TMP/module/skills/mymod" ]
  [ ! -d "$TMP/module/skills/example" ]
  run "$REPO/.taskfiles/scripts/lint-structure.sh" --module "$TMP"
  [ "$status" -eq 0 ]
}
@test "new:skill rejects a non-kebab-case name" {
  run bash -c "cd '$TMP' && bash scripts/new-skill.sh --name Foo_Bar --desc x"
  [ "$status" -ne 0 ]
}
@test "new:agent rejects a desc containing a slash" {
  run bash -c "cd '$TMP' && bash scripts/new-agent.sh --name x --desc 'a/b'"
  [ "$status" -ne 0 ]
}
@test "render escapes & and \\ literally in the rendered file" {
  ( cd "$TMP" && bash scripts/new-skill.sh --name escapee --desc 'foo & bar \ baz' --kind auto )
  grep -F 'foo & bar \ baz' "$TMP/module/skills/escapee/SKILL.md"
}
@test "new:skill prompts for name and desc when omitted" {
  ( cd "$TMP" && printf 'greeter\nUse when greeting.\n' | bash scripts/new-skill.sh --kind auto )
  [ -f "$TMP/module/skills/greeter/SKILL.md" ]
  run "$REPO/.taskfiles/scripts/lint-structure.sh" --module "$TMP"
  [ "$status" -eq 0 ]
}
@test "new:agent prompts for name and desc when omitted" {
  ( cd "$TMP" && printf 'checker\nReviews things.\n' | bash scripts/new-agent.sh )
  [ -f "$TMP/module/agents/checker.md" ]
}
@test "new:mcp prompts for the server key when omitted" {
  ( cd "$TMP" && printf 'db\n' | bash scripts/new-mcp.sh )
  [ -f "$TMP/module/mcps.json" ]
  grep -q '"db"' "$TMP/module/mcps.json"
}
@test "new:mcp defaults to server when the prompt is left blank" {
  ( cd "$TMP" && printf '\n' | bash scripts/new-mcp.sh )
  grep -q '"server"' "$TMP/module/mcps.json"
}
@test "init prompts for name and desc when omitted" {
  ( cd "$TMP" && printf 'mymod\nMy module.\n' | bash scripts/init.sh )
  [ -d "$TMP/module/skills/mymod" ]
  [ ! -d "$TMP/module/skills/example" ]
}
@test "new:skill with no input and no tty errors instead of hanging" {
  run bash -c "cd '$TMP' && bash scripts/new-skill.sh --kind auto </dev/null"
  [ "$status" -ne 0 ]
}
