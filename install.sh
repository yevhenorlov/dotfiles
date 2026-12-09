#!/bin/bash

# variables
DotfilesPath="$HOME/code/dotfiles"
ConfigPath="$HOME/.config"

if [[ -d "$DotfilesPath" ]]; then
  : # noop
else
  echo "ERROR: $DotfilesPath does not exist. Make sure you've cloned dotfiles correctly: https://github.com/yevhenorlov/dotfiles#installation"
  exit
fi

if [[ -d "$ConfigPath" ]]; then
  : # noop
else
  echo "Config path $ConfigPath does not exist. Creating..."
  mkdir "$ConfigPath"
fi
# check if nvim directory exists
if [[ -d "$ConfigPath/nvim" ]]; then
  : # noop
else
  echo "Creating nvim directory..."
  mkdir -p "$ConfigPath/nvim"
fi

# oh-my-zsh (unattended: don't touch .zshrc, change shell, or start zsh)
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# zsh
ln -sfn "$DotfilesPath/zsh/.zshrc" "$HOME/.zshrc"
ln -sfn "$DotfilesPath/zsh/.zshrc_modules" "$HOME/.zshrc_modules"
if [[ ! -d "$ZSH_CUSTOM" ]]; then
  echo "\$ZSH_CUSTOM not found, add symlink manually"
else
  ln -sfn "$DotfilesPath/zsh/themes/lambda_minimal.zsh-theme" "$ZSH_CUSTOM/themes/lambda_minimal.zsh-theme"
fi

# git
ln -sfn "$DotfilesPath/.gitconfig" "$HOME/.gitconfig"
ln -sfn "$DotfilesPath/.gitignore_global" "$HOME/.gitignore_global"

# neovim
ln -sfn "$DotfilesPath/nvim/colors/" "$ConfigPath/nvim/colors"
ln -sfn "$DotfilesPath/nvim/lua/" "$ConfigPath/nvim/lua"
ln -sfn "$DotfilesPath/nvim/init.lua" "$ConfigPath/nvim/init.lua"

# tmux
ln -sfn "$DotfilesPath/.tmux.conf" "$HOME/.tmux.conf"
ln -sfn "$DotfilesPath/tmux-sessionizer" "/opt/homebrew/bin/tmux-sessionizer"
ln -sfn "$DotfilesPath/tmux-cht.sh" "/opt/homebrew/bin/tmux-cht.sh"

# karabiner — link the whole directory: Karabiner saves by replacing
# karabiner.json, which breaks a file-level symlink
KarabinerPath="$ConfigPath/karabiner"
if [[ -e "$KarabinerPath" && ! -L "$KarabinerPath" ]]; then
  KarabinerBackup="$KarabinerPath.bak.$(date +%Y%m%d%H%M%S)"
  echo "Backing up existing $KarabinerPath to $KarabinerBackup"
  mv "$KarabinerPath" "$KarabinerBackup"
fi
ln -sfn "$DotfilesPath/karabiner" "$KarabinerPath"

# rex — link the whole directory so init.lua can require files beside it
RexPath="$ConfigPath/rex"
if [[ -e "$RexPath" && ! -L "$RexPath" ]]; then
  RexBackup="$RexPath.bak.$(date +%Y%m%d%H%M%S)"
  echo "Backing up existing $RexPath to $RexBackup"
  mv "$RexPath" "$RexBackup"
fi
ln -sfn "$DotfilesPath/rex" "$RexPath"

# claude
if command -v claude &>/dev/null; then
  SkillsPath="$HOME/.claude/skills"
  # Bail if something real (not our symlink) is already there — otherwise
  # `ln -sfn` would nest the link inside it (~/.claude/skills/skills).
  if [[ -e "$SkillsPath" && ! -L "$SkillsPath" ]]; then
    echo "ERROR: $SkillsPath already exists and is not a symlink. Back it up or remove it, then re-run."
    exit 1
  fi
  ln -sfn "$DotfilesPath/claude/skills" "$SkillsPath"
else
  echo "Claude not installed. Skipping \`skills\` symlink..."
fi

# node version manager + a default Node (mason.nvim needs npm for most LSPs)
brew install fnm
fnm install --lts
fnm default lts-latest
eval "$(fnm env --shell bash)"

# go (mason.nvim builds gopls with it)
brew install go

# npm dependencies that were not handled by mason.nvim etc.
# to update the list, check
# npm list -g --depth 0
npm install -g prettier tldr typescript @vue/language-server

# for faster search from Telescope.nvim
brew install ripgrep

# zsh: direnv oh-my-zsh plugin + syntax highlighting sourced at the end of .zshrc
brew install direnv zsh-syntax-highlighting

# tmux + fzf (tmux-sessionizer and tmux-cht.sh pick with fzf)
brew install tmux fzf

# GitHub CLI (Claude skills and global CLAUDE.md rely on it; run `gh auth login` once)
brew install gh

# git pager for diff and show (.gitconfig); brew, not npm, so it survives fnm switching Node versions
brew install diff-so-fancy

# tmux plugin manager (.tmux.conf runs it), then install the plugins it lists
TpmPath="$HOME/.tmux/plugins/tpm"
if [[ ! -d "$TpmPath" ]]; then
  git clone https://github.com/tmux-plugins/tpm "$TpmPath"
fi
tmux start-server \; source-file "$HOME/.tmux.conf"
"$TpmPath/bin/install_plugins"
