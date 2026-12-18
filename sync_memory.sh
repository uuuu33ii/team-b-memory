#!/usr/bin/env bash
# sync_memory.sh — team-b-memory 同步工具
# 用法:
#   sync_memory.sh pull                     拉取最新到本地
#   sync_memory.sh push <file>              提交更新单个文件
#   sync_memory.sh note <member> <topic>    追加记忆笔记并自动提交
set -euo pipefail

BRANCH="main"

if [[ -z "${GH_TOKEN:-}" ]]; then
  echo "错误: 请先 export GH_TOKEN=<token>（禁止硬编码）" >&2
  exit 1
fi

AUTH_URL="https://x-access-token:${GH_TOKEN}@github.com/uuuu33ii/team-b-memory.git"

git remote set-url origin "$AUTH_URL" 2>/dev/null || git remote add origin "$AUTH_URL"

pull() {
  git fetch origin "$BRANCH"
  git rebase "origin/$BRANCH" || { echo "rebase 冲突，请手动解决后重试"; exit 1; }
  echo "已拉取最新内容。"
}

push_file() {
  [[ -f "$1" ]] || { echo "文件不存在: $1" >&2; exit 1; }
  pull
  git add "$1"
  git commit -m "deliverable: $(git config user.name 2>/dev/null || echo agent) - 更新 $1"
  git push origin "$BRANCH"
  echo "已推送: $1"
}

note() {
  local member="$1" topic="$2"
  [[ -n "$member" && -n "$topic" ]] || { echo "用法: $0 note <member> <topic>" >&2; exit 1; }
  local f="memory/${member}.md"
  pull
  mkdir -p memory
  [[ -f "$f" ]] || echo "# ${member} 的长期记忆" > "$f"
  cat >> "$f" <<EOF

## [$(date '+%F %T')] ${topic}
- （在此追加笔记内容）
EOF
  git add "$f"
  git commit -m "memory: ${member} - note ${topic}"
  git push origin "$BRANCH"
  echo "已追加笔记并推送: $f"
}

case "${1:-}" in
  pull) pull ;;
  push) shift; push_file "$@" ;;
  note) shift; note "$@" ;;
  *) echo "用法: $0 {pull|push <file>|note <member> <topic>}" >&2; exit 1 ;;
esac
