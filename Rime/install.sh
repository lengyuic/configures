#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
target="$HOME/Library/Rime"
if [[ -L "$target" ]]; then
  echo "目標是符號連結，請先確認同步目錄並手動合併。" >&2
  exit 1
fi
if [[ -d "$target" ]]; then
  backup=$(mktemp -d "$HOME/Library/Rime-backup-XXXXXXXX")
  cp -R "$target" "$backup/Rime"
  echo "原配置已備份至 $backup/Rime"
fi
mkdir -p "$target"
cp -R config/. "$target/"
echo "已安裝至 ${target}，請從鼠鬚管選單選擇「重新部署」。"
