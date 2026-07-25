# Module instructions

This module ships `cranky-review`, an explicit `/cranky-review` skill that runs a
deliberately uncharitable "fickle FOSS user" review of a project's shipped surface
and writes a cited P0/P1/P2 report to `.cranky-review/`. The review methodology lives
in the `cranky-reviewer` agent, which the skill dispatches so the long review runs
in its own context.

Honor the lola contract: `cranky-review` is explicit-only — its description carries
`DO NOT AUTO-INVOKE.` and it has a `/cranky-review` command wrapper, so never phrase
it for auto-invocation. Keep the skill and agent bodies complete, and treat the
module as done only when `lola` installs it cleanly (`task check`).
