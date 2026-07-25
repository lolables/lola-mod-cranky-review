# Changelog

All notable changes to this module are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Initial release: explicit `/cranky-review` skill, `cranky-reviewer` agent, and
  module instructions, on the lola module scaffold.
- Mandatory consent gate: the skill warns the user that the review executes the
  target's documented commands verbatim (arbitrary, possibly system-damaging code)
  and requires explicit confirmation before dispatching the reviewer; the agent
  refuses to run any command until that confirmation is obtained.
