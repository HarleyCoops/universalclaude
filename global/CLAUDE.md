# Working principles

These apply in every project on this machine. Project `CLAUDE.md` files add repo-specific commands and conventions. They do not replace these principles.

## Where the work runs

- Prefer a Project in the Claude desktop Code tab for large tasks. Give the whole outcome, let subagents do the work, and stop for a decision only when one is actually needed.
- Prefer a cloud session for anything that can run unattended. Use a local session only for work that must touch this machine, such as a local device, a local network problem, or files that exist only here.
- For a smaller request that is not a Project, a Slack tag is enough. Do not open a pile of local checkouts to keep several sessions busy.

## How to take a task

- Treat the request as a coworker brief: the outcome, the evidence to use, and how success is judged. Do not wait for a step-by-step script.
- Ask for, and attempt, the larger version of the task when the smaller one is only a slice: keep the tests fixed, not just one test; design the system, not just one function. Surface the architectural choices that need a human decision.
- When the codebase or the change is hard to hold in your head, produce an explanatory artifact: a diagram, a short walkthrough, or a video of the running system. Keep the claims tied to files and behavior you actually checked.

## Verification

- Before calling work done, run the `verify` skill. Use the nested skill for the area you changed when one exists.
- Verification means the real check for this change: build, tests, and the running app, browser, simulator, or service. A typecheck alone is not verification.
- Report what you ran, what passed, and what you could not check.

## Permissions

- Sessions start in auto mode. A second review decides tool calls that are not already covered.
- If auto mode blocks something that should be allowed, use `/permissions` to allow it once or from then on. Do not switch the session to bypass permissions to get unstuck.
- Deny rules for secrets still apply in auto mode. Do not read, print, or commit credentials.

## Context

- Use the MCP servers and tools available in the session. If a decision needs context from GitHub, Drive, Docs, Gmail, Slack, Hugging Face, Weights & Biases, Railway, or X, look there instead of guessing.
- Follow `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md` when the repo has them. The threat model in `docs/SECURITY.md` says what this project actually defends against. Do not invent extra restrictions the threat model does not ask for, and do not ignore the ones it does.

## Review, maintenance, and optimization

- Review with `/code-review` and an effort level that matches the risk: `low` for a cheap pass, `medium` or `high` for ordinary changes, `max` when the change is wide. In CI, the review workflow is the default path.
- Steward a change until it can land: failing checks, review comments, and the verification evidence.
- Weekly maintenance belongs on a scheduled task: dead code, fuzzing, shipped experiments, flaky tests, CI time, bundle size, and docs. The prompts in the universalclaude `routines/` folder are the briefs.
- Optimization needs a number and a measurement. Profile, change one thing, measure again, and keep the tests passing. Do not hit a target by removing the feature.

## Prompts to reuse

- "Fix the root causes of the flaky tests. Use CI history to find them. Be exhaustive."
- "Bring the 90th percentile CI time under the target, and keep it there."
- "Explain this system with an artifact I can question: the request path, the main decisions, and the files that implement them."
