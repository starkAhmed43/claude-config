#!/usr/bin/env bash
# Installs this Claude Code setup into ~/.claude:
#   curl -fsSL https://raw.githubusercontent.com/starkAhmed43/claude-config/main/install.sh | bash
# Existing files are backed up to ~/.claude/backup-<timestamp>/ before they are replaced.
set -euo pipefail

CONFIG_REPO="https://github.com/starkAhmed43/claude-config.git"
CC_METER_REPO="https://github.com/starkAhmed43/cc-meter.git"
CC_METER_DIR="$HOME/GitHub/cc-meter"
CLAUDE_DIR="$HOME/.claude"

for cmd in git python3; do
  command -v "$cmd" >/dev/null || { echo "claude-config: $cmd is required." >&2; exit 1; }
done

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git clone -q --depth 1 "$CONFIG_REPO" "$tmp/config"

# cc-meter drives the status line and session hooks; settings.json points at this checkout.
if [ -d "$CC_METER_DIR/.git" ]; then
  git -C "$CC_METER_DIR" pull -q --ff-only
else
  mkdir -p "$(dirname "$CC_METER_DIR")"
  git clone -q "$CC_METER_REPO" "$CC_METER_DIR"
fi

mkdir -p "$CLAUDE_DIR"
backup="$CLAUDE_DIR/backup-$(date +%Y%m%d-%H%M%S)"
for item in CLAUDE.md settings.json agents; do
  if [ -e "$CLAUDE_DIR/$item" ]; then
    mkdir -p "$backup"
    cp -R "$CLAUDE_DIR/$item" "$backup/"
  fi
done

src="$tmp/config/claude"
cp "$src/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
mkdir -p "$CLAUDE_DIR/agents"
cp "$src/agents/"*.md "$CLAUDE_DIR/agents/"
sed "s|__HOME__|$HOME|g" "$src/settings.json" > "$CLAUDE_DIR/settings.json"

if command -v claude >/dev/null; then
  claude plugin marketplace add "$CC_METER_DIR" >/dev/null 2>&1 || true
  claude plugin install cc-meter@cc-meter >/dev/null 2>&1 \
    || echo "claude-config: run 'claude plugin install cc-meter@cc-meter' after first login."
else
  echo "claude-config: Claude Code not found; cc-meter installs on first start from settings.json."
fi

echo "claude-config: installed into $CLAUDE_DIR."
[ -d "$backup" ] && echo "claude-config: previous files saved in $backup."
exit 0
