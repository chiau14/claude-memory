#!/usr/bin/env bash
# 由 cron 定期執行：commit 本機變更 -> pull --rebase -> push
set -uo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO" || exit 1
exec 9>"$REPO/.git/sync.lock"
flock -n 9 || exit 0
git add -A
git diff --cached --quiet || git commit -q -m "auto: $(hostname) $(date '+%F %T')"
git pull -q --rebase --autostash origin main || { echo "$(date) pull 失敗，可能有衝突，請手動處理"; exit 1; }
git push -q origin main || echo "$(date) push 失敗"
