# Project instructions

Fill this in for the repo. Keep it short: commands, layout, and rules Claude cannot infer from the code.

## Commands

- Install:
- Build:
- Test:
- Run:
- Lint:

## Layout

- Where the app starts:
- Where tests live:
- Areas that have their own `.claude/skills/verify/SKILL.md`:

## Working rules

- Read `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` before changing behavior, UI, or security-sensitive code.
- After a code change, run the `verify` skill for the area you touched. If none exists, run the repo-level verify skill.
- Prefer the outcome over a prescribed sequence. Ask when a product or architecture choice is not written down.
- Do not commit secrets. Do not read `.env` files unless the task is explicitly about local configuration and the deny rules allow it.

## Done means

The change is built, tested, and checked in the running app or service. The report says what was verified and what was not.
