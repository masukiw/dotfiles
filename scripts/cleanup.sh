#!/bin/bash
# Cleanup script for modern dotfiles
# Removes stowed configurations and optionally cleans up installed tools

set -e

echo "╔══════════════════════════════════════════════════════════╗"
echo "║  Dotfiles Cleanup Script                                ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "This script will help you remove dotfiles configurations."
echo ""

# Function to unstow a package
unstow_package() {
    local package=$1
    local name=$2

    if [ -d "$package" ]; then
        read -p "Unstow $name? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            # Temporarily disable exit-on-error to handle stow failures gracefully
            set +e
            stow -D -t ~/. "$package"
            local status=$?
            # Re-enable exit-on-error for the rest of the script
            set -e

            if [ "$status" -eq 0 ]; then
                echo "✓ $name unstowed"
            else
                echo "✗ Failed to unstow $name (stow exited with code $status)"
                echo "   Please check that 'stow' is installed and that there are no conflicting files."
            fi
        fi
    fi
}

# Unstow configurations
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Step 1: Unstow Configurations"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

unstow_package "zsh" "Zsh configuration"
unstow_package "nvim" "Neovim configuration"
unstow_package "git" "Git configuration"
unstow_package "starship" "Starship prompt"
unstow_package "atuin" "Atuin history"
unstow_package "ghostty" "Ghostty terminal"
unstow_package "zellij" "Zellij multiplexer"
unstow_package "cnmplayer" "CNMPlayer CAVA integration"
unstow_package "aerospace" "AeroSpace window manager"
unstow_package "sketchybar" "SketchyBar status bar"
unstow_package "tmux" "Tmux configuration"

# Clean up cache and generated files
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Step 2: Clean Cache Files"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

read -p "Remove zsh cache files? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf ~/.cache/zsh
    rm -f ~/.zcompdump*
    rm -f ~/.zsh_history
    rm -f ~/.zshrc.zwc
    rm -f ~/.zsh_plugins.zsh
    rm -f ~/.cache/brew-prefix
    echo "✓ Zsh cache cleaned"
fi

read -p "Remove Neovim cache and plugins? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf ~/.local/share/nvim
    rm -rf ~/.local/state/nvim
    rm -rf ~/.cache/nvim
    echo "✓ Neovim cache and plugins removed"
fi

read -p "Remove Atuin database? (WARNING: This deletes your shell history!) (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf ~/.local/share/atuin
    echo "✓ Atuin database removed"
fi

read -p "Remove Zellij cache? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf ~/.cache/zellij
    echo "✓ Zellij cache removed"
fi

# Optional: Uninstall packages
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Step 3: Uninstall Packages (Optional)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Do you want to uninstall Homebrew packages?"
echo "This will remove all tools installed by the dotfiles setup."
echo ""

read -p "Uninstall packages? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "Uninstalling packages..."

    # Core tools
    packages=(
        "antidote"
        "starship"
        "atuin"
        "zellij"
        "eza"
        "bat"
        "fd"
        "ripgrep"
        "sd"
        "zoxide"
        "bottom"
        "procs"
        "dust"
        "duf"
        "fzf"
        "direnv"
        "mise"
        "git-delta"
        "lazygit"
        "lazydocker"
        "git-absorb"
        "httpie"
        "jq"
        "yq"
        "glow"
        "tlrc"
    )

    for pkg in "${packages[@]}"; do
        if brew list "$pkg" &>/dev/null; then
            brew uninstall "$pkg" 2>/dev/null && echo "✓ Uninstalled $pkg" || echo "⚠ Failed to uninstall $pkg"
        fi
    done

    # Cask
    if brew list --cask ghostty &>/dev/null; then
        brew uninstall --cask ghostty 2>/dev/null && echo "✓ Uninstalled Ghostty" || echo "⚠ Failed to uninstall Ghostty"
    fi

    echo ""
    echo "Note: Core tools like git, neovim, tmux, and stow were not removed."
    echo "You can remove them manually if needed."
fi

# Restore shell
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Step 4: Restore Default Shell"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

if [ -f ~/.zshrc ]; then
    echo "⚠ Warning: ~/.zshrc still exists (not managed by stow)"
    read -p "Remove ~/.zshrc? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm ~/.zshrc
        echo "✓ ~/.zshrc removed"
    fi
fi

if [ -f ~/.gitconfig ]; then
    echo "⚠ Warning: ~/.gitconfig still exists (not managed by stow)"
    read -p "Remove ~/.gitconfig? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm ~/.gitconfig
        echo "✓ ~/.gitconfig removed"
    fi
fi

# Summary
echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║  Cleanup Complete!                                       ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo "  1. Restart your terminal: exec \$SHELL"
echo "  2. Your shell should now use default configurations"
echo ""
echo "To reinstall dotfiles:"
echo "  cd ~/dotfiles"
echo "  sh ./scripts/install.sh"
echo ""
