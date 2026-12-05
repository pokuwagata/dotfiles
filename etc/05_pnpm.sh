#!/bin/sh
# pnpm（スタンドアロン版）を $PNPM_HOME（~/Library/pnpm）にインストールする
if command -v pnpm >/dev/null 2>&1; then
  echo "pnpm is already installed: $(command -v pnpm)"
  exit 0
fi
curl -fsSL https://get.pnpm.io/install.sh | sh -
