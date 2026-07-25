# lola-mod-cranky-review

An installable [lola](https://lobstertrap.org/lola/) module that runs a
deliberately uncharitable **cranky FOSS-user review** of a project: it follows the
docs verbatim, tests the shipped surface, and files an evidence-cited report of
every place the docs and reality disagree.

> 🤖 This project was written with LLM (AI) assistance. 🤖

## What it does

Installs an explicit `/cranky-review` command. Because the review runs the target
project's documented commands verbatim — install scripts, `curl … | sh` one-liners,
build steps — which is arbitrary, possibly untrusted code, it **first asks you to
confirm** before running anything. Once you consent, it dispatches the
`cranky-reviewer` agent, which:

- follows the README's install and quick-start paths literally and times them,
- holds the tool to CLI norms (`--help`, `--version`, exit codes, `NO_COLOR`,
  `XDG_*`, clean Ctrl-C, greppable output, clean uninstall),
- cites every finding with a `path/to/file:line` anchor and a verbatim quote,
- runs an adversarial self-review pass so weak findings die before they ship, and
- writes `./.cranky-review/<YYYY-MM-DD>.md` with a one-paragraph
  verdict, P0/P1/P2 findings, a fairness section, a ranked top-10 fix list, and the
  test environment.

The full methodology lives in `module/agents/cranky-reviewer.md`.

## Prerequisites

- lola, the module installer:

  ```sh
  uv tool install git+https://github.com/LobsterTrap/lola@v0.4.4
  ```

- [uv](https://docs.astral.sh/uv/) — provides `uvx`, used by `task lint:content`.
- [task](https://taskfile.dev) — runs every gate (`task check`, `task lint`,
  `task test`).

## Install

```sh
lola mod add -n cranky-review ./
lola install cranky-review
```

Scripted, non-interactive:

```sh
lola mod add -n cranky-review ./
lola install cranky-review -a claude-code --scope user -f
```

Then run `/cranky-review` in your assistant.

## Uninstall

```sh
lola uninstall cranky-review
lola mod rm -f cranky-review
```

## Quality gates

`task check` runs everything a reviewer expects to be green:

1. `task lint` — structural linter (frontmatter, descriptions, explicit/wrapper
   pairing).
2. `task lint:content` — `skillsaw@latest lint --strict`.
3. `task test` — installs the module through lola into a sandboxed HOME at both user
   and project scope and asserts the files land where lola promises.

`task cleanroom` repeats the install-verify inside a fresh UBI10 container.

## License

[MIT](LICENSE). lola is a separate project with its own license.
