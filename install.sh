
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# DOTFILES INSTALLER
# ==========================================

DOTFILES_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_DIR="$HOME/.config"
LOCAL_BIN="$HOME/.local/bin"
LOCAL_SHARE="$HOME/.local/share"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

# ==========================================
# COLORS
# ==========================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
RESET='\033[0m'

info() {
    echo -e "${BLUE}[INFO]${RESET} $1"
}

success() {
    echo -e "${GREEN}[OK]${RESET} $1"
}

warn() {
    echo -e "${YELLOW}[BACKUP]${RESET} $1"
}

error() {
    echo -e "${RED}[ERROR]${RESET} $1" >&2
}

# ==========================================
# DISTRIBUTION DETECTION
# ==========================================

if [[ ! -f /etc/os-release ]]; then
    error "Cannot detect Linux distribution."
    exit 1
fi

source /etc/os-release

echo ""
echo "=========================================="
echo "          DOTFILES INSTALLER"
echo "=========================================="
echo ""

info "Distribution: $PRETTY_NAME"
info "Dotfiles: $DOTFILES_DIR"

# ==========================================
# DIRECTORY SETUP
# ==========================================

mkdir -p "$CONFIG_DIR" "$LOCAL_BIN" "$LOCAL_SHARE"

# ==========================================
# BACKUP FUNCTION
# ==========================================

backup() {
    local target="$1"
    local backup_path="${target}.backup.${TIMESTAMP}"

    if [[ -e "$target" || -L "$target" ]]; then
        warn "$target"
        mv -- "$target" "$backup_path"
        success "Backup created: $backup_path"
    fi
}

# ==========================================
# SYMLINK FUNCTION
# ==========================================

link_config() {
    local source="$1"
    local target="$2"

    if [[ ! -e "$source" ]]; then
        error "Source does not exist: $source"
        return 1
    fi

    mkdir -p "$(dirname "$target")"

    if [[ -L "$target" ]] &&
       [[ "$(readlink -f "$target")" == "$(readlink -f "$source")" ]]; then
        success "Already linked: $target"
        return 0
    fi

    backup "$target"
    ln -s "$source" "$target"

    success "Linked: $target"
}

# ==========================================
# PACKAGE INSTALLATION
# ==========================================

install_packages() {
    echo ""
    info "Installing system packages..."

    case "$ID" in
        arch|endeavouros|manjaro)
            sudo pacman -Syu --needed \
                git \
                hyprland \
                hyprland-guiutils \
                kitty \
                ghostty \
                quickshell \
                qt6-declarative \
                qt6-wayland \
                fastfetch \
                zsh \
                zsh-autosuggestions \
                zsh-completions \
                zsh-syntax-highlighting \
                zoxide \
                awww \
                imagemagick \
                grim \
                slurp \
                satty \
                wl-clipboard \
                xdg-desktop-portal-hyprland
            ;;

        fedora)
            sudo dnf install -y \
                git \
                kitty \
                ghostty \
                fastfetch \
                zsh \
                zoxide \
                grim \
                slurp \
                ImageMagick

            warn "Hyprland and Quickshell may need additional repositories or installation steps."
            ;;

        ubuntu|debian|linuxmint|pop)
            sudo apt update

            sudo apt install -y \
                git \
                kitty \
                fastfetch \
                zsh \
                zoxide \
                grim \
                slurp \
                imagemagick

            warn "Hyprland and Quickshell may need additional repositories or installation steps."
            ;;

        *)
            error "Unsupported distribution: $ID"
            return 1
            ;;
    esac

    success "Package installation finished."
}

# ==========================================
# DISTRIBUTION INFORMATION
# ==========================================

case "$ID" in
    arch|endeavouros|manjaro)
        info "Arch-based distribution detected."
        ;;
    fedora)
        info "Fedora detected."
        ;;
    ubuntu|debian|linuxmint|pop)
        info "Debian-based distribution detected."
        ;;
    *)
        warn "Unrecognized distribution: $ID"
        ;;
esac

# ==========================================
# OPTIONAL PACKAGE INSTALLATION
# ==========================================

read -r -p "You want to system packages? [y/N] " answer

if [[ "$answer" =~ ^[Yy]$ ]]; then
    install_packages
else
    info "Aight you dont want this."
fi

# ==========================================
# REPOSITORY LINK
# ==========================================

info "Registering dotfiles repository..."

link_config "$DOTFILES_DIR" "$LOCAL_SHARE/dotfiles"

# ==========================================
# CONFIGURATION LINKS
# ==========================================

info "Installing configurations..."

link_config "$DOTFILES_DIR/hypr/.config/hypr" "$CONFIG_DIR/hypr"
link_config "$DOTFILES_DIR/kitty/.config/kitty" "$CONFIG_DIR/kitty"
link_config "$DOTFILES_DIR/ghostty/.config/ghostty" "$CONFIG_DIR/ghostty"
link_config "$DOTFILES_DIR/quickshell/.config/quickshell" "$CONFIG_DIR/quickshell"
link_config "$DOTFILES_DIR/.zed/settings.json" "$CONFIG_DIR/zed/settings.json"

# ==========================================
# CUSTOM SCRIPT WRAPPERS
# ==========================================

info "Installing custom scripts..."

for script in "$DOTFILES_DIR"/scripts/*; do
    [[ -f "$script" ]] || continue

    name="$(basename "$script")"
    target="$LOCAL_BIN/$name"
    expected_path="$HOME/.local/share/dotfiles/scripts/$name"

    if [[ -f "$target" ]] && grep -Fq "$expected_path" "$target"; then
        success "Already installed: $name"
        continue
    fi

    backup "$target"

    cat > "$target" <<EOF
#!/usr/bin/env bash
exec "\$HOME/.local/share/dotfiles/scripts/$name" "\$@"
EOF

    chmod +x "$target"
    success "Installed: $name"
done

# ==========================================
# FINISH
# ==========================================

echo ""
echo "=========================================="
echo "       DOTFILES INSTALLATION COMPLETE"
echo "=========================================="
echo ""

success "Configurations linked."
success "Custom scripts installed."

info "Wallpapers remain in:"
echo "  $DOTFILES_DIR/wallpapers"

info "Installed scripts are available in:"
echo "  $LOCAL_BIN"

echo ""
info "Restart your session if necessary."
