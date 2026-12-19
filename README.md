# claude-config

My Claude Code setup: global `CLAUDE.md`, subagents, and `settings.json`, with the
[cc-meter](https://github.com/starkAhmed43/cc-meter) status line.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/starkAhmed43/claude-config/main/install.sh | bash
```

Needs `git` and `python3`. The script:

1. Clones cc-meter to `~/GitHub/cc-meter`, or updates it if it is there.
2. Backs up any existing `~/.claude/CLAUDE.md`, `settings.json` and `agents/` to
   `~/.claude/backup-<timestamp>/`.
3. Installs the files from `claude/`, with `__HOME__` in `settings.json` set to your home folder.
4. Registers the cc-meter plugin when the `claude` command is available.

Run it again at any time to update.

## Note

`settings.json` sets `permissions.defaultMode` to `bypassPermissions` and skips its warning.
Claude Code then runs every tool without asking. Change that key if you do not want this.
