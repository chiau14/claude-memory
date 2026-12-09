---
name: claude-memory-sync
description: Claude Code memory is synced across servers via the ~/claude-memory git repo, one folder per project
metadata:
  type: reference
---

Memory dirs under `~/.claude/projects/*/memory` are symlinks into `~/claude-memory/<project>/` (private GitHub repo), mapped per server by `hosts/<host>.conf` and created with `link.sh <host>`. `~/.claude/CLAUDE.md` links to `global/CLAUDE.md`. `sync.sh` runs from cron to commit/pull/push.

**How to apply:** when the user starts a new project, add a line to every `hosts/*.conf` and rerun `link.sh` on each server; set up was done 2026-12-09 on biiclab (old server).
