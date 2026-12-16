#!/bin/bash
# doti3 Bootstrap Script
# Installs prerequisites, clones repo, links mise config, and runs full setup
set -euo pipefail

echo "🚀 Installing prerequisites..."

network_check() {
	if ping -c 1 archlinux.org &>/dev/null; then
		echo "Network check passed."
		return 0
	else
		echo "ERROR: Network unreachable. Please check your internet connection."
		return 1
	fi
}

if ! network_check; then
	exit 1
fi

# Install git and base-devel if missing (base-devel required for makepkg / yay)
if ! command -v git &>/dev/null || ! pacman -Qq base-devel &>/dev/null; then
	echo "Installing git and base-devel..."
	if ! sudo pacman -S --needed --noconfirm git base-devel; then
		echo "ERROR: Failed to install git and base-devel."
		exit 1
	fi
fi

# Install yay (AUR helper) if missing
if ! command -v yay &>/dev/null; then
	echo "Installing yay..."
	if ! git clone https://aur.archlinux.org/yay.git /tmp/yay || ! (cd /tmp/yay && makepkg -si --noconfirm); then
		echo "ERROR: Failed to build/install yay."
		rm -rf /tmp/yay
		exit 1
	fi
	rm -rf /tmp/yay
fi

# Install mise if missing
if ! command -v mise &>/dev/null; then
	echo "Installing mise..."
	if ! curl -fsSL https://mise.run | sh; then
		echo "ERROR: Failed to install mise."
		exit 1
	fi
	export PATH="$HOME/.local/share/mise/shims:$PATH"
fi

# Clone repo if not already present
if [[ ! -d "$HOME/.config/doti3" ]]; then
	echo "Cloning doti3 repo..."
	if ! git clone https://github.com/Rinfella/dotfiles-i3.git "$HOME/.config/doti3"; then
		echo "ERROR: Failed to clone doti3 repo."
		exit 1
	fi
fi

# Link mise config first so mise reads doti3/mise/config.toml (tools, dotfiles, tasks)
mkdir -p "$HOME/.config"
ln -sfn "$HOME/.config/doti3/mise" "$HOME/.config/mise"

cd "$HOME/.config/doti3"

# Install configured mise tools and run full setup
echo "⚙️ Installing mise runtimes..."
if ! mise install --yes; then
	echo "ERROR: mise install failed."
	exit 1
fi

echo "⚙️ Running full setup..."
if ! mise run setup; then
	echo "ERROR: mise setup failed."
	exit 1
fi

echo "✅ Setup complete!"

# Install linting and formatting tools
LINT_TOOLS=(shellcheck shfmt ruff stylua)
for tool in "${LINT_TOOLS[@]}"; do
	if ! command -v "$tool" &>/dev/null; then
		echo "Installing $tool..."
		if [[ "$tool" == "ruff" ]]; then
			pip install --user ruff
		else
			sudo pacman -S --needed --noconfirm "$tool"
		fi
	else
		echo "$tool is already installed."
	fi
done

# Activate pre-commit hook
HOOK_SOURCE="$HOME/.config/doti3/pre-commit.sh"
HOOK_DEST="$HOME/.config/doti3/.git/hooks/pre-commit"
if [[ ! -L "$HOOK_DEST" ]]; then
	ln -sfn "$HOOK_SOURCE" "$HOOK_DEST"
	echo "Pre-commit hook activated."
else
	echo "Pre-commit hook already active."
fi
