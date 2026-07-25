# Working in this repository

This repo packages the cranky-FOSS-user review as an installable
[lola](https://lobstertrap.org/lola/) module. `module/agents/cranky-reviewer.md` is
the review's source of truth — its persona and full method.

## The one rule that matters

Nothing is done until lola installs it cleanly. Run `task check` — it lints
structure, checks content with skillsaw, and installs the module into an isolated
sandbox at both user and project scope.

## Layout

- `module/skills/cranky-review/SKILL.md` — explicit `/cranky-review` skill
  (orchestration: pick target, dispatch the agent, enforce the self-review gate).
- `module/commands/cranky-review.md` — the `/cranky-review` wrapper.
- `module/agents/cranky-reviewer.md` — the persona + method (the review's source of
  truth).
- `module/AGENTS.md` — instructions injected on install.
- Everything outside `module/` is authoring/verification scaffold lola never reads;
  see `docs/template-internals.md`.

## Contract reminders

- **Invocation is explicit, never auto.** The skill's description begins
  `DO NOT AUTO-INVOKE.` and is paired with its command wrapper; the structural
  linter enforces the pairing both ways.
- **The method is the product.** If skillsaw objects to a phrasing in the port, fix
  the phrasing, not the methodology.
- **Bodies are real.** No placeholders — skillsaw `--strict` rejects them.
- **Install/uninstall is lola's job**, documented in the README, not wrapped in
  Task targets.

## Grow it

`task new:skill|new:agent|new:mcp` add components; each prompts for anything you
don't pass. `task new:skill KIND=explicit` also generates the command wrapper.
