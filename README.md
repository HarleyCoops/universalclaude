# universalclaude

Central Claude Code setup for Christian Cooper. It turns Boris Cherny's December 23, 2026 thread, [how I use Claude Code today](https://x.com/bcherny/status/2135821781680509089), into files you can install on every machine and drop into every repo.

The setup is generic. It contains no tokens or secrets.

## The 12 principles

1. **Projects for large work.** Use the Code tab in the Claude desktop app. Give a Project a big task. Claude orchestrates subagents and comes back when it needs a decision. Use Slack Tag for the smaller requests.
2. **Cloud by default.** Run the work in the cloud so it can continue unattended. Use a local session only for tasks that must touch the local machine.
3. **Auto mode.** Start sessions in auto mode. A second Claude reviews tool calls. When it blocks something it should allow, teach it with `/permissions`.
4. **Verification.** Give Claude a way to check the work end to end. Keep a skill named `verify` in `.claude/skills/`. Nested skills can cover one area of a repo.
5. **Weekly routines.** Put maintenance on a schedule: dead code, fuzzing, shipped experiments, flaky tests, CI speed, bundle size, and docs.
6. **Coworker prompts.** Say the outcome, the evidence, and the standard. Do not script every step.
7. **Tools in every session.** Connect the MCP servers you already use, so Claude sees the same context you do.
8. **Principles in the repo.** Keep `docs/PRODUCT.md`, `docs/DESIGN.md`, and `docs/SECURITY.md`. The threat model tells Claude what this project actually defends against.
9. **Review in CI.** Automate code review, stewarding, and approvals. Use `/code-review` with an effort level when you review in a session.
10. **Optimization with a number.** Give a measurable target, profile, and iterate. Verify after each change.
11. **Explanatory artifacts.** Ask for diagrams, walkthroughs, and videos of a codebase or a change.
12. **Ask for the larger task.** Models keep improving. Ask for the whole outcome, and try again later if it is not possible yet.

## What gets installed

| Path in this repo | Where it goes | Role |
| --- | --- | --- |
| `global/CLAUDE.md` | `~/.claude/CLAUDE.md` | User-level working principles |
| `global/settings.json` | `~/.claude/settings.json` | Auto mode and secret deny rules |
| `global/settings.notes.md` | stays in this repo | Explains each settings key |
| `global/skills/verify` | `~/.claude/skills/verify` | End-to-end verification |
| `global/skills/optimize` | `~/.claude/skills/optimize` | Measurable optimization loop |
| `global/skills/explain` | `~/.claude/skills/explain` | Explanatory artifacts |
| `global/skills/review` | `~/.claude/skills/review` | Review and steward a change |
| `templates/repo/` | a target repo, via bootstrap | Repo instructions, principle docs, verify skill, review workflow |
| `routines/` | used as scheduled-task prompts | Weekly maintenance briefs |
| `mcp/mcp.json` | added by hand as user MCP servers | Tool connections, placeholders only |
| `.github/workflows/claude-review.yml` | this repo, and the repo template | Claude review on pull requests |

User settings and user skills apply to local sessions on that machine. A cloud session reads the repo clone, not `~/.claude`. Commit the repo templates if cloud sessions should follow the same verify skill and principle docs. See [cloud environments](https://code.claude.com/docs/en/cloud-environments).

`permissions.defaultMode: "auto"` has to live in user settings. Claude Code ignores `auto` in a project's `.claude/settings.json`.

## Install

Linux, macOS, and Raspberry Pi:

```bash
./install.sh
./install.sh --copy
./install.sh bootstrap /path/to/repo
```

Windows PowerShell:

```powershell
.\install.ps1
.\install.ps1 -Copy
.\install.ps1 bootstrap C:\path\to\repo
```

Install is idempotent. If a destination already exists and is not already this setup, the installer copies it to `~/.claude/backups/universalclaude-<timestamp>/` and then symlinks or copies the new file. A second run leaves an unchanged install alone.

Bootstrap copies `templates/repo` into the target repo and skips any file that already exists.

Set `CLAUDE_CONFIG_DIR` or pass `--config-dir` / `-ConfigDir` if Claude Code should use a config directory other than `~/.claude`.

## After install

1. Start Claude Code and run `/status`. Confirm user settings loaded and the session is in auto mode.
2. If auto mode blocks a command you would have allowed, run `/permissions` and allow it once or always.
3. Add the MCP servers from `mcp/README.md`. Export the placeholder variables in your shell. Do not commit tokens.
4. Bootstrap each repo, then fill in the template commands and the product, design, and security docs.
5. Add `ANTHROPIC_API_KEY` to the repo's GitHub Actions secrets so the review workflow can run.
6. Create weekly scheduled tasks from the prompts in `routines/`.

## Settings

`global/settings.json` is strict JSON. The keys are documented in `global/settings.notes.md` and were checked against the [Claude Code settings reference](https://code.claude.com/docs/en/settings-reference).

The file sets auto mode, denies reads of common secret files, and asks before a force push. It does not pre-approve broad shell access. Teach the classifier with `/permissions` as you work.

## Review workflow

`.github/workflows/claude-review.yml` uses `anthropics/claude-code-action@v1` and reads `secrets.ANTHROPIC_API_KEY`. The inputs match the action's current README: `anthropic_api_key`, `prompt`, and `claude_args`. The review runs at medium effort and posts comments on the pull request.

Fork pull requests are skipped by the action unless you explicitly allow them. If `ANTHROPIC_API_KEY` is not set, the review steps are skipped. Add the secret before expecting a review.

## Use

- Large task: open a Project and describe the outcome.
- Local-only task: start a local session.
- After a change: run `/verify`, or let Claude invoke the verify skill.
- Optimization: `/optimize` with a number to hit.
- Explanation: `/explain`.
- Review in a session: `/code-review medium`, or another effort level from `low` through `max`. `ultra` is the separate cloud review.

## Source

Principles are from Boris Cherny's thread of December 23, 2026. Product behavior, settings keys, skill locations, MCP config shape, and scheduled tasks follow the Claude Code docs at [code.claude.com](https://code.claude.com/docs).
