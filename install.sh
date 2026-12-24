#!/usr/bin/env bash
# Install the user-level Claude Code files from this repo, or copy repo templates.
# Linux, macOS, and Raspberry Pi. Safe to run more than once.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
MODE="symlink"
COMMAND="install"
TARGET=""

usage() {
  cat <<'EOF'
Usage:
  ./install.sh [--copy] [--config-dir DIR]
  ./install.sh bootstrap TARGET_REPO [--config-dir DIR]

Install backs up existing ~/.claude files, then symlinks (default) or copies:
  global/CLAUDE.md          -> ~/.claude/CLAUDE.md
  global/settings.json      -> ~/.claude/settings.json
  global/skills/<name>/     -> ~/.claude/skills/<name>/

bootstrap copies templates/repo into TARGET_REPO and leaves existing files alone.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --copy)
      MODE="copy"
      shift
      ;;
    --config-dir)
      CONFIG_DIR="$2"
      shift 2
      ;;
    bootstrap)
      COMMAND="bootstrap"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      if [[ "$COMMAND" == "bootstrap" && -z "$TARGET" ]]; then
        TARGET="$1"
        shift
      else
        echo "Unknown argument: $1" >&2
        usage >&2
        exit 1
      fi
      ;;
  esac
done

backup_root() {
  local stamp
  stamp="$(date +%Y%m%d-%H%M%S)"
  echo "$CONFIG_DIR/backups/universalclaude-$stamp"
}

same_link() {
  local dest="$1"
  local src="$2"
  [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]
}

install_path() {
  local src="$1"
  local dest="$2"
  local backup_dir="$3"

  if [[ "$MODE" == "symlink" ]] && same_link "$dest" "$src"; then
    echo "unchanged  $dest"
    return
  fi

  if [[ "$MODE" == "copy" && -e "$dest" && ! -L "$dest" ]]; then
    if [[ -d "$src" && -d "$dest" ]] && diff -rq "$src" "$dest" >/dev/null 2>&1; then
      echo "unchanged  $dest"
      return
    fi
    if [[ -f "$src" && -f "$dest" ]] && cmp -s "$src" "$dest"; then
      echo "unchanged  $dest"
      return
    fi
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -p "$backup_dir"
    local rel="${dest#"$CONFIG_DIR"/}"
    mkdir -p "$backup_dir/$(dirname "$rel")"
    cp -a "$dest" "$backup_dir/$rel"
    rm -rf "$dest"
    BACKED_UP=1
    echo "backed up  $dest"
  fi

  mkdir -p "$(dirname "$dest")"
  if [[ "$MODE" == "symlink" ]]; then
    ln -s "$src" "$dest"
    echo "linked     $dest"
  else
    cp -a "$src" "$dest"
    echo "copied     $dest"
  fi
}

BACKED_UP=0

do_install() {
  local backup
  backup="$(backup_root)"
  mkdir -p "$CONFIG_DIR/skills"

  install_path "$ROOT/global/CLAUDE.md" "$CONFIG_DIR/CLAUDE.md" "$backup"
  install_path "$ROOT/global/settings.json" "$CONFIG_DIR/settings.json" "$backup"

  local skill
  for skill in "$ROOT"/global/skills/*; do
    [[ -d "$skill" ]] || continue
    install_path "$skill" "$CONFIG_DIR/skills/$(basename "$skill")" "$backup"
  done

  if [[ "$BACKED_UP" -eq 1 ]]; then
    echo "Backups are in $backup"
  fi
  echo "User config directory: $CONFIG_DIR"
  echo "Sign in locally with: claude, then /login using the Claude subscription. No API key is required."
  echo "For CI, run claude setup-token and save it with: gh secret set CLAUDE_CODE_OAUTH_TOKEN -R HarleyCoops/universalclaude"
  echo "MCP servers are not written to ~/.claude.json. See mcp/README.md."
}

copy_missing() {
  local src="$1"
  local dest="$2"
  if [[ -e "$dest" ]]; then
    echo "kept       $dest"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  cp -a "$src" "$dest"
  echo "added      $dest"
}

do_bootstrap() {
  local target="$1"
  if [[ -z "$target" ]]; then
    echo "bootstrap needs a target repo path" >&2
    exit 1
  fi
  if [[ ! -d "$target" ]]; then
    echo "Target repo does not exist: $target" >&2
    exit 1
  fi

  local src dest rel
  while IFS= read -r -d '' src; do
    rel="${src#"$ROOT/templates/repo/"}"
    dest="$target/$rel"
    copy_missing "$src" "$dest"
  done < <(find "$ROOT/templates/repo" -type f -print0)
}

if [[ "$COMMAND" == "bootstrap" ]]; then
  do_bootstrap "$TARGET"
else
  do_install
fi
