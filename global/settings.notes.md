# `settings.json` keys

Claude Code settings files are strict JSON. Comments and trailing commas are a syntax error, so the keys are explained here. Every key below is listed in the [settings reference](https://code.claude.com/docs/en/settings-reference).

Install this file as `~/.claude/settings.json`. `permissions.defaultMode` values `auto` and `bypassPermissions` take effect from user or managed settings, not from a repo's `.claude/settings.json`.

| Key | Value | Why |
| --- | --- | --- |
| `$schema` | `https://json.schemastore.org/claude-code-settings.json` | Editor autocomplete and validation. The published schema can lag a new CLI release. |
| `permissions.defaultMode` | `auto` | New sessions start in auto mode. A classifier reviews tool calls that are not already allowed. If auto mode is unavailable, Claude Code starts in Manual instead. |
| `permissions.deny` | Secret-file `Read` rules | Deny rules apply in every mode, including auto. `Read(//**/.env)` matches a `.env` file anywhere on the filesystem. `~/` rules match the home directory. |
| `permissions.ask` | Force-push command prefixes | A force push still asks, even in auto mode. Ordinary `git push` is left to the classifier. |

## What this file leaves unset

- `autoMode`: unset, so the classifier keeps its built-in rules. If you add rules later, include the literal `"$defaults"` in each array you set.
- `autoMode.classifyAllShell`: default `false`. Narrow allow rules such as `Bash(npm test)` can skip the classifier. Set it to `true` only if you want every shell command classified.
- `permissions.allow`: empty on purpose. Teach auto mode with `/permissions` when it blocks something you would have allowed.
- `permissions.denyInsteadOfPrompting`: unset. Turn it on only for unattended runs that should deny a leftover prompt instead of waiting.
- `disableAutoMode`: unset. Setting it to `"disable"` removes auto mode.

## Cloud sessions

A cloud session does not read the `~/.claude/settings.json` on your machine. `cloud/setup.sh` copies this file into the cloud container. Select the permission mode in the session's mode menu, because `defaultMode` is not documented to apply there. Commit repo rules you need in the cloud to the repository, and put personal cloud preferences in the environment setup described in the [cloud environments docs](https://code.claude.com/docs/en/cloud-environments).
