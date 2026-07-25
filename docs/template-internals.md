# Template internals

This is the maintainer-facing companion to the root `AGENTS.md`. Where
`AGENTS.md` tells an author or agent what to do, this document explains how the
scaffold that supports them works, so a future maintainer can change it safely.

## What makes `module/` an installable lola module

`lola mod add` and `lola install` operate on the `module/` directory, not the
repo root. `.taskfiles/scripts/lint-structure.sh` encodes the minimum shape lola
expects:

- `module/skills/<name>/SKILL.md`: a skill, with YAML frontmatter (`name`,
  `description`) followed by its body.
- `module/agents/<name>.md`: a subagent, same frontmatter shape.
- `module/commands/<name>.md`: a slash-command wrapper.
- `module/mcps.json`: MCP server definitions, keyed under `mcpServers`.
- `module/AGENTS.md`: instructions injected for whichever assistant installs the
  module.

Everything outside `module/` (the `.taskfiles/scripts/`, `test/`,
`Taskfile.yml`, `Containerfile`, CI config, this doc) is repo scaffolding for
authoring and verifying the module. lola never reads it.

## Stub templates and the `@@TOKEN@@` convention

The four stub bodies a new component is built from live in
`.taskfiles/scripts/templates/`:

- `skill-auto.SKILL.md` / `skill-explicit.SKILL.md`
- `agent.md`
- `command.md`
- `mcps.json`

The stubs use two literal placeholder tokens, `@@NAME@@` and `@@DESC@@`,
instead of real values (`command.md` and `mcps.json` need only `@@NAME@@`).
They are excluded from `.skillsaw.yaml` (see below)
because they are template source, not module content. A skill body that
literally contains `@@DESC@@` would (rightly) fail `skillsaw --strict`.

`.taskfiles/scripts/lib/scaffold.sh` provides the single `render()` function
that turns a stub into a real file:

```sh
render() {
  local name_escaped desc_escaped
  name_escaped=$(printf '%s' "$NAME" | sed -e 's/[&\\]/\\&/g')
  desc_escaped=$(printf '%s' "${DESC:-}" | sed -e 's/[&\\]/\\&/g')
  sed -e "s/@@NAME@@/$name_escaped/g" -e "s/@@DESC@@/$desc_escaped/g" "$1"
}
```

`NAME` and `DESC` are substituted with `sed`, whose replacement text treats `&`
(whole-match backreference) and `\` (escape introducer) specially. Before
substitution, `render()` backslash-escapes any `&` or `\` in the caller's
`NAME`/`DESC`, so a description containing either character is inserted
literally instead of corrupting the output or erroring out on a dangling
escape. `scaffold.sh` is sourced, not executed, by every script that needs it,
so `render()`, `validate_name()`, `guard_desc()`, and `prompt_missing()` live
in one place rather than four copies.

`prompt_missing VARNAME "prompt"` reads a value into the named variable when it
is empty, so `task init` and every `task new:*` prompt for anything you don't
pass on the command line. It is EOF-safe: with no input (a non-interactive run,
or `</dev/null`), the read leaves the variable empty and the caller's own
required-argument check reports the error instead of the script hanging. That is
what keeps the scaffold usable in scripts and CI as well as interactively.

## How `init` and `new:*` use the stubs

- `.taskfiles/scripts/init.sh` (`task init`) renders `skill-auto.SKILL.md` into
  `module/skills/<name>/SKILL.md`, deletes the placeholder
  `module/skills/example` directory, and then does two narrow `sed` rewrites: it
  changes the Taskfile's `MODULE: example` default to the new name, and it
  replaces backticked `` `example` `` (only backticked, not the bare word) in
  `module/AGENTS.md` and `README.md`. That precision matters. A blanket
  word-boundary replace would also mangle prose like "for example" or
  "example.com", and this template's own README uses both, so `task init` must
  leave them untouched.
- `.taskfiles/scripts/new-skill.sh` (`task new:skill`) renders
  `skill-auto.SKILL.md`, or for `KIND=explicit` both `skill-explicit.SKILL.md`
  and `command.md` (the wrapper lint-structure.sh will then require).
- `.taskfiles/scripts/new-agent.sh` (`task new:agent`) renders `agent.md`.
- `.taskfiles/scripts/new-mcp.sh` (`task new:mcp`) renders `mcps.json`, and
  refuses to run if `module/mcps.json` already exists. Merging JSON by hand in
  shell is out of scope; edit the existing file directly instead.

## The six structural invariants (`.taskfiles/scripts/lint-structure.sh`)

`task lint` enforces exactly these, and nothing more:

1. At least one installable component exists under `module/`: a skill, a
   command, an agent, `mcps.json`, or `AGENTS.md`.
2. Every skill (`module/skills/*/SKILL.md`) starts with `---` frontmatter and
   has a `description:` field.
3. Every agent (`module/agents/*.md`) starts with `---` frontmatter and has a
   `description:` field.
4. `module/AGENTS.md`, if present, is non-empty.
5. Explicit/wrapper pairing is bidirectional. Any skill whose `description:`
   contains `DO NOT AUTO-INVOKE` must have a matching
   `module/commands/<name>.md`, and every command wrapper must name a skill that
   actually exists. An orphaned wrapper is also an error.
6. `mcps.json`, if present, is structurally valid: it has a `mcpServers` root
   key, and no server entry uses `"type": "remote"` (lola supports `http`/`sse`
   for remote servers; `remote` is not a real transport). This check is skipped
   with a warning if `jq` is unavailable.

These are cheap, offline, and don't need lola installed, so they run as the fast
first gate. Content quality (placeholder prose, weak descriptions) is skillsaw's
job, not this script's.

## The install oracle (`.taskfiles/scripts/verify-lola-module.sh`)

Structural and content lint can't catch "lola actually refuses to install
this." `task test` runs the real `lola` binary against a fully sandboxed
environment:

- `HOME` and `LOLA_HOME` are redirected into a fresh `mktemp -d` sandbox for the
  duration of the script, so a user-scope install never touches the real
  `~/.claude` or `~/.lola`.
- The module is installed from a copy of `module/` inside that same sandbox
  (`cp -R "$SRC/module" "$WORK/module"`), and `lola mod add` / `lola install`
  run with `$WORK` as the current directory. That is why a project-scope install
  (which writes into the current directory, e.g. `./.claude/`) lands inside the
  disposable sandbox instead of the repo checkout. It is also why this repo can
  safely commit a root `AGENTS.md`: nothing the oracle does writes into the real
  repo root, so the verify step can't clobber the authoring guide.
- After install, the script asserts the expected artifact exists
  (`$HOME/.claude/skills/<name>/SKILL.md` for `--scope user`,
  `$WORK/.claude/skills/<name>/SKILL.md` for `--scope project`) and dumps the
  sandbox tree on failure to make a broken install debuggable.
- The sandbox directory is always removed on exit via a `trap`, on success or
  failure.

`task test` runs this once per scope (`user`, `project`) against the Taskfile's
`MODULE` variable, the module's identity for the gates, which `task init`
rewrites to your module name. That is deliberately separate from the
`NAME`/`DESC` inputs that `init` and `new:*` consume, which default to empty so
the scripts prompt for them. `task cleanroom` runs the identical two commands
again, but inside a freshly built UBI10 container, so the oracle's result does
not depend on whatever is already installed on the host.

## The container-engine abstraction

`Taskfile.yml` resolves a `CONTAINER_ENGINE` variable once, at parse time:

```sh
command -v podman >/dev/null 2>&1 && echo podman || { command -v docker >/dev/null 2>&1 && echo docker || echo ""; }
```

Every `cleanroom:*` task reads `{{.CONTAINER_ENGINE}}` instead of hardcoding
`podman` or `docker`, so contributors on either engine get the same commands. A
precondition on `cleanroom:build` fails fast with a clear message if neither is
on `PATH`, before the slower build and run steps run.

## The `.skillsaw.yaml` version-pin gotcha

`task lint:content` runs `uvx skillsaw@latest lint --strict .`, always the
latest release, so a stale `uvx` cache never silently pins this repo to an
older, weaker linter. But skillsaw's ruleset version is a separate concern from
the binary version. `.skillsaw.yaml` sets `version: "0.17.0"` because if that
key is omitted, skillsaw assumes `0.6.0` and disables every rule added since. A
strict-mode run would then look green while silently skipping most of what
`--strict` is supposed to catch. Because the linter runs as `skillsaw@latest`,
keep this `version:` key in sync with whatever that currently resolves to, or
content lint quietly gets weaker instead of failing loudly.

`.skillsaw.yaml` also excludes `.taskfiles/scripts/templates/**` and
`test/fixtures/**` from the repo-wide `skillsaw lint --strict .` run. The former
holds `@@NAME@@`/`@@DESC@@` tokens that are template source, not authored
content; the latter holds fixtures that `test/lint-structure.bats` needs to stay
structurally broken to prove the linter catches them. `module/` itself is
deliberately not excluded. It must pass skillsaw on its own merits, same as any
real module built from this template.

## Why install/uninstall are not Taskfile targets

`lola mod add`, `lola install`, `lola uninstall`, and `lola mod rm` are
documented directly in the README, not wrapped in `task` targets. Installing and
uninstalling a module is an end-user operation against a tool (`lola`) that
already owns scope selection, assistant targeting, and force/interactive
prompts. Wrapping it in Task would mean re-implementing or shadowing lola's own
flag surface (`-a`, `--scope`, `-f`) inside this repo's Taskfile, and that
duplication would drift the moment lola adds a flag. Task's job here is authoring
and verification (`init`, `new:*`, `lint`, `test`, `check`, `cleanroom`);
installing the result is lola's job.
