#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
   echo "CRITICAL ERROR: Do not run setup.sh as root/sudo! Run it as your normal user." >&2
   exit 1
fi

DOTFILES_REPO="git@github.com:CatalinPlesu/dotfiles.git"
DOWNLOADS_DIR="$HOME/Downloads/dotfiles"
CONFIG_DIR="$HOME/.config"

echo "==> Setting up environment for user: $USER"

# -----------------------------------------------------------------------------
# 1. Shell Setup
# -----------------------------------------------------------------------------
FISH_PATH="$(which fish 2>/dev/null || true)"
if [[ -n "$FISH_PATH" ]]; then
  if [[ "$SHELL" != "$FISH_PATH" ]]; then
    echo "==> Changing default shell to Fish..."
    chsh -s "$FISH_PATH"
  fi
fi

# -----------------------------------------------------------------------------
# 2. Download to ~/Downloads/dotfiles & Copy Everything to ~/.config
# -----------------------------------------------------------------------------
echo "==> Cloning repository into $DOWNLOADS_DIR..."
if [[ -d "$DOWNLOADS_DIR" ]]; then
  rm -rf "$DOWNLOADS_DIR"
fi

git clone "$DOTFILES_REPO" "$DOWNLOADS_DIR"

echo "==> Preparing $CONFIG_DIR..."
mkdir -p "$CONFIG_DIR"

echo "==> Copying all content (including .git and hidden files) into $CONFIG_DIR..."
cp -aT "$DOWNLOADS_DIR" "$CONFIG_DIR"

echo "==> Cleaning up temporary download directory..."
rm -rf "$DOWNLOADS_DIR"

# -----------------------------------------------------------------------------
# 3. Keyd Symlinking Setup
# -----------------------------------------------------------------------------
KEYD_DOTFILES_DIR="$CONFIG_DIR/keyd"

if [[ -d "$KEYD_DOTFILES_DIR" ]]; then
  echo "==> Found keyd config in dotfiles. Symlinking directory directly to /etc/keyd..."
  
  # Remove existing /etc/keyd directory or file if present
  sudo rm -rf /etc/keyd

  # Symlink the entire directory
  sudo ln -sfn "$KEYD_DOTFILES_DIR" /etc/keyd

  echo "==> Enabling and restarting keyd daemon..."
  sudo systemctl enable --now keyd
  sudo systemctl restart keyd
else
  echo "NOTICE: No keyd directory found at $KEYD_DOTFILES_DIR. Skipping keyd symlinking."
fi

# -----------------------------------------------------------------------------
# 4. Toolchain Initializations
# -----------------------------------------------------------------------------
if command -v rustup &>/dev/null; then
  echo "==> Initializing Rust stable toolchain..."
  rustup default stable
fi

echo "==> Setup complete! Dotfiles deployed and keyd configuration symlinked."
