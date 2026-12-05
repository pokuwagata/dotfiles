#!/bin/sh
# Homebrew をインストールし、Brewfile のパッケージを入れる
set -e

if [ ! -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# インストール直後のシェルでも brew を使えるようにする
eval "$(/opt/homebrew/bin/brew shellenv)"

brew bundle install --file="$(dirname "$0")/Brewfile"
