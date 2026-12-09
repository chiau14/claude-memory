#!/usr/bin/env bash
# 用法: ./link.sh <host>   例如 ./link.sh biiclab
# 依 hosts/<host>.conf 把 ~/.claude/projects/<key>/memory 指到本 repo 的資料夾。
# 已存在的實體記憶資料夾會先合併進 repo（不覆蓋），再備份到 ~/.claude/memory-backup-<時間>/。
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
HOST="${1:?用法: ./link.sh <host>}"
CONF="$REPO/hosts/$HOST.conf"
[[ -f "$CONF" ]] || { echo "找不到 $CONF"; exit 1; }
BACKUP="$HOME/.claude/memory-backup-$(date +%Y%m%d-%H%M%S)"

while read -r folder path; do
  [[ -z "$folder" || "$folder" == \#* ]] && continue
  key="$(printf '%s' "$path" | sed 's/[^A-Za-z0-9]/-/g')"
  target="$HOME/.claude/projects/$key/memory"
  mkdir -p "$REPO/$folder" "$(dirname "$target")"
  touch "$REPO/$folder/MEMORY.md"
  if [[ -L "$target" ]]; then
    rm "$target"
  elif [[ -d "$target" ]]; then
    cp -n "$target"/* "$REPO/$folder/" 2>/dev/null || true
    mkdir -p "$BACKUP/$key"
    mv "$target" "$BACKUP/$key/"
    echo "已備份 $target -> $BACKUP/$key/"
  fi
  ln -s "$REPO/$folder" "$target"
  echo "$folder  <-  $target"
done < "$CONF"

# 跨專案偏好
if [[ -e "$HOME/.claude/CLAUDE.md" && ! -L "$HOME/.claude/CLAUDE.md" ]]; then
  mkdir -p "$BACKUP" && mv "$HOME/.claude/CLAUDE.md" "$BACKUP/"
fi
ln -sfn "$REPO/global/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
echo "global/CLAUDE.md  <-  ~/.claude/CLAUDE.md"
