#!/bin/bash
# doti3 Bootstrap Script
# Installs prerequisites, clones repo, links mise config, and runs full setup
set -euo pipefail

echo "🚀 Installing prerequisites..."

# Install git and base-devel if missing (base-devel required for makepkg / yay)
if ! command -v git &>/dev/null || ! pacman -Qq base-devel &>/dev/null; then
    echo "Installing git and base-devel..."
    sudo pacman -S --needed --noconfirm git base-devel
fi

# Install yay (AUR helper) if missing
if ! command -v yay &>/dev/null; then
    echo "Installing yay..."
    git clone https://aur.archlinux.org/yay.git /tmp/yay
    (cd /tmp/yay && makepkg -si --noconfirm)
    rm -rf /tmp/yay
fi

# Install mise if missing
if ! command -v mise &>/dev/null; then
    echo "Installing mise..."
    curl -fsSL https://mise.run | sh
    export PATH="$HOME/.local/share/mise/shims:$PATH"
fi

# Clone repo if not already present
if [[ ! -d "$HOME/.config/doti3" ]]; then
    echo "Cloning doti3 repo..."
    git clone https://github.com/Rinfella/dotfiles-i3.git "$HOME/.config/doti3"
fi

# Link mise config first so mise reads doti3/mise/config.toml (tools, dotfiles, tasks)
mkdir -p "$HOME/.config"
ln -sfn "$HOME/.config/doti3/mise" "$HOME/.config/mise"

cd "$HOME/.config/doti3"

# Install configured mise tools and run full setup
echo "⚙️ Installing mise runtimes..."
mise install --yes

echo "⚙️ Running full setup..."
mise run setup

echo "✅ Setup complete!"
