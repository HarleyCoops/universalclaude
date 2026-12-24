---
name: review
description: Review a change for correctness bugs and say what must be fixed before it lands. Use when asked to review a diff, branch, or pull request.
---

# Review

Review the change the way a careful steward would. Look for bugs the author would want caught before merge.

## Do this

1. Read the diff and the surrounding code it depends on.
2. Check the change against the repo `CLAUDE.md` and, when present, `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md`.
3. Look for correctness bugs, broken edge cases, and security issues that the project's threat model actually cares about.
4. If the repo can be built and run, use the `verify` skill on the changed behavior when the review depends on runtime evidence.
5. Separate findings:
   - Must fix before merge
   - Should fix
   - Optional

In a Claude Code session, `/code-review` with an effort level is the built-in review. Use `low` for a cheap pass, `medium` or `high` for ordinary work, and `max` when the change is wide. This skill is the brief when you are reviewing without that command, or when the review also has to steward the change.

## Report

Lead with whether the change is ready to land. Then list findings with the file and the reason. Do not pad the review with style nits unless they hide a bug or break a written project rule.
