# claude-memory

Claude Code 的記憶，跨 server 同步。每個專案一個資料夾。

| 資料夾 | 內容 |
|---|---|
| `global/` | 跨專案偏好，連到 `~/.claude/CLAUDE.md` |
| `home/` | 從家目錄開的雜項對話 |
| `mmofusion/` | MMoFusion × FACodec |

## 新 server 設定
```bash
git clone git@github.com:chiau14/claude-memory.git ~/claude-memory
~/claude-memory/link.sh <host>        # host 對應 hosts/<host>.conf
crontab -e   # 加入: */15 * * * * $HOME/claude-memory/sync.sh >> $HOME/claude-memory/.sync.log 2>&1
```

## 開新專案
1. 在每台 `hosts/*.conf` 加一行：`<資料夾名>  <專案路徑>`
2. 每台各跑一次 `./link.sh <host>`
3. 之後在該專案目錄裡開 Claude Code，記憶就會寫進對應資料夾
