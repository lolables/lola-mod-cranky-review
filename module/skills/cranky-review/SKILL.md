---
name: cranky-review
description: DO NOT AUTO-INVOKE. Internal implementation of the /cranky-review command — dispatches a fickle FOSS-user review of a project's shipped surface and writes a cited report to .cranky-review/.
---

# Cranky-user review

This skill runs only through its `/cranky-review` command wrapper. It orchestrates
a deliberately uncharitable review of a project's *shipped* surface — docs versus
reality, CLI-norm violations, install footguns, and safety-affordance gaps — and
produces an evidence-cited report. The methodology lives in the `cranky-reviewer`
agent; this skill picks the target, dispatches that agent, and enforces the
acceptance gate.

## Steps

1. **Confirm consent (mandatory — before anything else).** Warn the user, in plain
   terms, that this review runs the target project's *own documented commands*
   verbatim — install scripts, `curl … | sh` one-liners, build and test steps,
   uninstallers — which execute arbitrary, possibly untrusted code and can modify or
   damage this system. Ask them to confirm they want to proceed. Do not resolve the
   target, create any files, or dispatch the reviewer until they explicitly confirm;
   if they decline, stop here.
2. **Resolve the target.** Review the current project unless the user named another
   path. Treat the target's README (or its stated docs entry point) as the
   authoritative surface to test.
3. **Prepare output.** Ensure `./.cranky-review/` exists; that is where the report
   lands.
4. **Dispatch the reviewer.** Launch the `cranky-reviewer` agent against the target,
   noting that the user has confirmed consent. It carries the full persona and method
   and runs in its own context so the long review does not crowd this conversation.
5. **Enforce the self-review gate.** The report is not accepted until the agent has
   run its adversarial self-review pass: every P0 (the report's highest-severity tier),
   and every finding that asserts
   something is missing, ignored, or produces nothing, must survive an explicit
   attempt to refute it, or be downgraded or cut. Reject a report that skipped this
   pass and send it back. The gate is symmetric: reject a report both for a shipped
   finding that failed refutation **and** for a differentiating capability never
   exercised. If the report reveals the project's headline workflow (the capability its
   README sells as the reason to use it) was skipped for any reason — including "hard to
   set up" or "the docs agree" — reject it and send it back to exercise that workflow for
   real, fixtures included.
6. **Verify and report.** Confirm the agent wrote
   `./.cranky-review/<YYYY-MM-DD>.md` with the required sections (verdict, P0/P1/P2
   findings, things I did like, top-10 fix list, test environment). Surface the path
   to the user. The command is not done until that file exists and is well-formed, and
   confirms the report shows the differentiating workflow was actually exercised
   (captured commands + output), not deferred.
