#!/bin/sh
# pnpm（スタンドアロン版）を $PNPM_HOME（~/Library/pnpm）にインストールし、
# グローバルパッケージを入れる
set -e

export PNPM_HOME="$HOME/Library/pnpm"
export PATH="$PNPM_HOME/bin:$PATH"

if [ -x "$PNPM_HOME/bin/pnpm" ]; then
  echo "pnpm is already installed: $PNPM_HOME/bin/pnpm"
else
  curl -fsSL https://get.pnpm.io/install.sh | sh -
fi

# グローバルパッケージ（常に最新を入れる）
pnpm add -g \
  ccstatusline@latest
