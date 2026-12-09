#!/bin/bash

# ディレクトリをリンクする。リンク先が実ディレクトリなら退避してから貼る
link_dir() {
  local src=$1 dest=$2
  if [ -d "$dest" ] && [ ! -L "$dest" ]; then
    local backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    mv "$dest" "$backup"
    echo "moved existing $dest to $backup"
  fi
  ln -sfhi "$src" "$dest"
}

abspath=$(pwd)
ln -sfi $abspath/.vimrc ~/.vimrc
link_dir "$abspath/.vim" ~/.vim
ln -sfi $abspath/.zshrc ~/.zshrc
ln -sfi $abspath/.zshenv ~/.zshenv
mkdir -p ~/.config
link_dir "$abspath/.config/sheldon" ~/.config/sheldon
link_dir "$abspath/.config/ghostty" ~/.config/ghostty
link_dir "$abspath/.config/yazi" ~/.config/yazi
link_dir "$abspath/.config/nvim" ~/.config/nvim
link_dir "$abspath/.config/ccstatusline" ~/.config/ccstatusline
link_dir "$abspath/.config/cmux" ~/.config/cmux
mkdir -p ~/.claude/skills
ln -sfi $abspath/claude/CLAUDE.md ~/.claude/CLAUDE.md
link_dir "$abspath/claude/skills/html-explainer" ~/.claude/skills/html-explainer
link_dir "$abspath/claude/skills/wt-worktree-workflow" ~/.claude/skills/wt-worktree-workflow

echo 'done'
