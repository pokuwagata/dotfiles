#!/bin/sh
# install/ 配下のインストールスクリプトを順番に実行する
# どれかが失敗したらそこで止まる
set -e

dir="$(dirname "$0")"

for script in brew.sh pnpm.sh claude_code.sh claude_statusline.sh; do
  echo "==> $script"
  sh "$dir/$script"
done

echo "==> all done"
