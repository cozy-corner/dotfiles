#!/bin/bash

ln -sf ~/dotfiles/.vimrc ~/.vimrc
ln -sf ~/dotfiles/.zshrc ~/.zshrc
ln -sf ~/dotfiles/.tmux.conf ~/.tmux.conf
ln -sf ~/dotfiles/.gitconfig ~/.gitconfig
mkdir -p ~/.config/git
ln -sf ~/dotfiles/git/ignore ~/.config/git/ignore
ln -sf ~/dotfiles/.ideavimrc ~/.ideavimrc
mkdir -p ~/.config/nvim
rm -f ~/.config/nvim/init.vim  # 古い設定を削除
ln -sf ~/dotfiles/nvim/init.lua ~/.config/nvim/init.lua
ln -sf ~/dotfiles/nvim/markdown.css ~/.config/nvim/markdown.css
ln -sfn ~/dotfiles/nvim/after ~/.config/nvim/after
mkdir -p ~/.config/ghostty
rm -rf ~/.config/ghostty/config
ln -sf ~/dotfiles/ghostty/config ~/.config/ghostty/config
rm -rf ~/.config/ghostty/shaders
ln -sf ~/dotfiles/ghostty/shaders ~/.config/ghostty/shaders
mkdir -p ~/.config
rm -rf ~/.config/aerospace
ln -sf ~/dotfiles/aerospace ~/.config/aerospace
# karabiner.json 単体を symlink にすると変更検知されないため、ディレクトリごとリンクする
rm -rf ~/.config/karabiner
ln -sf ~/dotfiles/karabiner ~/.config/karabiner
mkdir -p ~/.config/gh
rm -f ~/.config/gh/config.yml
ln -sf ~/dotfiles/gh/config.yml ~/.config/gh/config.yml
mkdir -p ~/.claude
rm -f ~/.claude/rules
ln -sf ~/dotfiles/claude/rules ~/.claude/rules
# ~/.claude/skills is a real dir: Claude Code writes synced/ and .trash/ into it
mkdir -p ~/.claude/skills
for d in ~/dotfiles/claude/skills/*/; do
  ln -sfn "${d%/}" ~/.claude/skills/"$(basename "$d")"
done
rm -f ~/.claude/settings.json
ln -sf ~/dotfiles/claude/settings.json ~/.claude/settings.json
rm -f ~/.claude/CLAUDE.md
ln -sf ~/dotfiles/claude/CLAUDE.md ~/.claude/CLAUDE.md
rm -f ~/.claude/statusline-command.sh
ln -sf ~/dotfiles/claude/statusline-command.sh ~/.claude/statusline-command.sh

# Cursor CLI (merge permissions into the live file; do not symlink it)
mkdir -p ~/.cursor
rm -f ~/.cursor/statusline-command.sh
ln -sf ~/dotfiles/cursor/statusline-command.sh ~/.cursor/statusline-command.sh
python3 ~/dotfiles/cursor/sync-from-claude.py

# opencode
mkdir -p ~/.config/opencode
rm -f ~/.config/opencode/AGENTS.md
ln -sf ~/dotfiles/agents/AGENTS.md ~/.config/opencode/AGENTS.md

# tealdeer
mkdir -p ~/.config/tealdeer
rm -f ~/.config/tealdeer/config.toml
ln -sf ~/dotfiles/tealdeer/config.toml ~/.config/tealdeer/config.toml

# atuin
mkdir -p ~/.config/atuin
rm -f ~/.config/atuin/config.toml
ln -sf ~/dotfiles/atuin/config.toml ~/.config/atuin/config.toml

# herdr
mkdir -p ~/.config/herdr
rm -f ~/.config/herdr/config.toml
ln -sf ~/dotfiles/herdr/config.toml ~/.config/herdr/config.toml

# hunk
mkdir -p ~/.config/hunk
rm -f ~/.config/hunk/config.toml
ln -sf ~/dotfiles/hunk/config.toml ~/.config/hunk/config.toml

# zed
mkdir -p ~/.config/zed
rm -f ~/.config/zed/settings.json
ln -sf ~/dotfiles/zed/settings.json ~/.config/zed/settings.json
rm -f ~/.config/zed/keymap.json
ln -sf ~/dotfiles/zed/keymap.json ~/.config/zed/keymap.json

# pi (auth.json は API キーなので管理対象外)
mkdir -p ~/.pi/agent
rm -f ~/.pi/agent/settings.json
ln -sf ~/dotfiles/pi/settings.json ~/.pi/agent/settings.json
rm -f ~/.pi/agent/keybindings.json
ln -sf ~/dotfiles/pi/keybindings.json ~/.pi/agent/keybindings.json
rm -f ~/.pi/agent/prompts
ln -sf ~/dotfiles/pi/prompts ~/.pi/agent/prompts
rm -f ~/.pi/agent/AGENTS.md
ln -sf ~/dotfiles/agents/AGENTS.md ~/.pi/agent/AGENTS.md
rm -f ~/.pi/agent/mcp.json
ln -sf ~/dotfiles/pi/mcp.json ~/.pi/agent/mcp.json
mkdir -p ~/.pi/agent/extensions
rm -f ~/.pi/agent/extensions/statusline.ts
ln -sf ~/dotfiles/pi/extensions/statusline.ts ~/.pi/agent/extensions/statusline.ts

# pi gondolin extension (ツール実行をローカル VM で隔離。別リポジトリ)
if [ -d ~/pi-gondolin/.git ]; then
  # 手元で編集中でも install.sh 全体は止めない
  git -C ~/pi-gondolin pull --ff-only || echo "warning: pi-gondolin の更新をスキップした"
else
  git clone git@github.com:cozy-corner/pi-gondolin.git ~/pi-gondolin
fi
mkdir -p ~/.pi/agent/extensions
rm -f ~/.pi/agent/extensions/gondolin
ln -sf ~/pi-gondolin ~/.pi/agent/extensions/gondolin
# --ignore-scripts: 依存の native build (ssh2 / cpu-features) を避ける
if [ ! -d ~/pi-gondolin/node_modules ]; then
  (cd ~/pi-gondolin && npm install --ignore-scripts)
fi

# pgcli
mkdir -p ~/.config/pgcli
rm -f ~/.config/pgcli/config
ln -sf ~/dotfiles/pgcli/config ~/.config/pgcli/config

# bat (delta/lazygit と共有する syntax テーマ置き場)
mkdir -p ~/.config/bat
rm -rf ~/.config/bat/themes
ln -sf ~/dotfiles/bat/themes ~/.config/bat/themes
bat cache --build

# zsh-abbr: .zshrcでABBR_USER_ABBREVIATIONS_FILEを直接指定するためsymlinkは不要

# Install CodeRabbit CLI
if ! command -v coderabbit &> /dev/null; then
    echo "Installing CodeRabbit CLI..."
    curl -fsSL https://cli.coderabbit.ai/install.sh | sh
else
    echo "CodeRabbit CLI is already installed"
fi
