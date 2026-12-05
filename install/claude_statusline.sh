#!/bin/sh
# Claude Code のステータスラインに ccstatusline を設定する
# ~/.claude/settings.json の他の設定は残し、statusLine だけを追加・上書きする
# 先に pnpm.sh で ccstatusline を入れておくこと
set -e

settings="$HOME/.claude/settings.json"
command="$HOME/Library/pnpm/bin/ccstatusline"

if [ ! -x "$command" ]; then
  echo "ccstatusline not found: $command (run install/pnpm.sh first)" >&2
  exit 1
fi

mkdir -p "$(dirname "$settings")"
[ -f "$settings" ] || echo '{}' > "$settings"

tmp=$(mktemp)
jq --arg cmd "$command" \
  '.statusLine = {type: "command", command: $cmd, padding: 0}' \
  "$settings" > "$tmp"
mv "$tmp" "$settings"

echo "statusLine set in $settings"
