#!/bin/sh
# Claude Code（ネイティブ版）を ~/.local/bin にインストールする
# cmux などのシムに惑わされないよう、command -v ではなくインストール先を見る
if [ -x "$HOME/.local/bin/claude" ]; then
  echo "claude is already installed: $HOME/.local/bin/claude"
  exit 0
fi
curl -fsSL https://claude.ai/install.sh | bash
