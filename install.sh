#!/usr/bin/env bash

# This script is executed by codespaces when the container is created. It
# symlinks the dotfiles in this repo to the home directory and installs any
# custom scripts.

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Symlink standard dotfiles in the repo root (excluding install.sh and README)
for file in "$DOTFILES_DIR"/.*; do
  filename="$(basename "$file")"
  if [[ -f "$file" && "$filename" != ".git" && "$filename" != ".gitignore" ]]; then
    ln -sf "$file" "$HOME/$filename"
  fi
done

# 2. Install custom scripts into ~/.local/bin
mkdir -p "$HOME/.local/bin"
cp "$DOTFILES_DIR/bin/cs-color" "$HOME/.local/bin/cs-color"
chmod +x "$HOME/.local/bin/cs-color"

# 3. Ensure ~/.local/bin is in PATH (if not already in your .bashrc/.zshrc)
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

# 4. Ensure jq is available for cs-color
if ! command -v jq &> /dev/null; then
  sudo apt-get update && sudo apt-get install -y jq
fi
