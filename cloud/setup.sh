#!/bin/bash
# Setup script for a Claude Code cloud environment.
# Installs the universalclaude CLAUDE.md, settings and skills into ~/.claude
# for every session. A failure prints a warning and does not stop the session.
SRC=/opt/universalclaude
URL=https://github.com/HarleyCoops/universalclaude

if [ -d "$SRC/.git" ]; then
  git -C "$SRC" pull -q --ff-only || echo "universalclaude: update failed, using the existing copy"
else
  git clone -q --depth 1 "$URL" "$SRC"
fi
bash "$SRC/install.sh" --copy || echo "universalclaude: install failed, session continues without it"
exit 0
