# MCP servers

`mcp.json` is a user-level template for the tools this setup expects in every session: GitHub, Google Drive, Google Docs, Gmail, Slack, Hugging Face, Weights & Biases, Railway, and X.

It contains URLs and environment-variable placeholders only. It does not contain tokens.

Claude Code itself should be signed in with the Claude subscription: run `claude`, then `/login`. A local API key is not required for that login. The placeholders below are only for the third-party MCP servers.

## Where Claude Code stores user servers

User-scoped MCP servers live in `~/.claude.json`, not in `~/.claude/settings.json`. That file also holds account state, so the installers do not rewrite it.

Add a server after you have exported its variable in your shell, for example:

```bash
claude mcp add-json --scope user github '{"type":"http","url":"https://api.githubcopilot.com/mcp/","headers":{"Authorization":"Bearer ${GITHUB_PERSONAL_ACCESS_TOKEN}"}}'
```

Or copy the entries you want from `mcp.json` and add them the same way. Project servers belong in a repo `.mcp.json` only when the whole team should share that server, and still only with placeholders.

Claude Code expands `${VAR}` in MCP config. A missing variable is left unexpanded and the server fails to authenticate. Do not commit a filled-in copy of this file.

## Auth notes

| Server | URL | Auth |
| --- | --- | --- |
| GitHub | `https://api.githubcopilot.com/mcp/` | Remote server. The template uses a personal access token placeholder. OAuth also works in clients that support it. |
| Google Drive | `https://drivemcp.googleapis.com/mcp/v1` | OAuth. Enable the Drive MCP API in the Google Cloud project first. |
| Google Docs | `https://docsmcp.googleapis.com/mcp/v1` | OAuth. Enable the Docs MCP API in the Google Cloud project first. |
| Gmail | `https://gmailmcp.googleapis.com/mcp/v1` | OAuth. Enable the Gmail MCP API in the Google Cloud project first. |
| Slack | `https://mcp.slack.com/mcp` | OAuth through a registered Slack app. Slack does not support dynamic client registration for this server. |
| Hugging Face | `https://huggingface.co/mcp` | Token optional for public Hub reads. `HF_TOKEN` is the placeholder when you want authenticated access. |
| Weights & Biases | `https://mcp.withwandb.com/mcp` | `Authorization: Bearer` with `WANDB_API_KEY`. |
| Railway | `https://mcp.railway.com` | OAuth. On a machine with the Railway CLI, `railway mcp` is the documented local alternative and needs no token in the config. |
| X | `https://api.x.com/mcp` | Native OAuth is the documented default. `X_BEARER_TOKEN` is the app-only bearer placeholder and is read-only. |

Connect a server only after you trust it. A server that can read mail, docs, or chat can also see whatever those accounts can see.

## Cloud sessions

A cloud session does not automatically inherit user MCP servers from your laptop. Add the connectors the cloud environment should have, and commit a repo `.mcp.json` only for servers that session is meant to load.
