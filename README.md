
# Koaz Dotfiles

My personal Linux desktop configuration built around Arch Linux, Hyprland, and Quickshell.

The goal of this repository is to make my Linux environment portable, organized, and easy to install on a new machine.

## Desktop Environment

| Component | Software |
|---|---|
| Window Manager | Hyprland |
| Desktop Shell | Quickshell |
| Terminal | Kitty |
| Secondary Terminal | Ghostty |
| Shell | Zsh |
| System Information | Fastfetch |
| Wallpaper Management | awww |
| Image Processing | ImageMagick |
| Editor | Zed |

## Repository Structure

```text
dotfiles/
├── .zed/
│   └── settings.json
├── ghostty/
│   └── .config/ghostty/
├── hypr/
│   └── .config/hypr/
├── kitty/
│   └── .config/kitty/
├── quickshell/
│   └── .config/quickshell/
├── scripts/
│   ├── island-wallpaper-apply-colors
│   ├── island-wallpaper-colors
│   ├── island-wallpaper-list
│   ├── island-wallpaper-restore
│   ├── island-wallpaper-set
│   ├── island-wallpaper-sync
│   └── screenshot
├── wallpapers/
└── install.sh
```

## Installation

### 1. Clone the repository

```bash
git clone YOUR_REPOSITORY_URL ~/Dev/dotfiles
cd ~/Dev/dotfiles
```

Replace `YOUR_REPOSITORY_URL` with your GitHub repository URL.

### 2. Make the installer executable

```bash
chmod +x install.sh
```

### 3. Run the installer

```bash
./install.sh
```

The installer detects your Linux distribution and can optionally install system packages.

It also:

- Creates configuration symlinks.
- Backs up existing configurations before replacing them.
- Registers the repository under `~/.local/share/dotfiles`.
- Installs custom scripts into `~/.local/bin`.

## Wallpaper System

Wallpapers are stored inside the repository:

```text
wallpapers/
```

Available commands:

| Command | Purpose |
|---|---|
| `island-wallpaper-list` | List available wallpapers |
| `island-wallpaper-set` | Change wallpaper |
| `island-wallpaper-restore` | Restore saved wallpaper |
| `island-wallpaper-sync` | Synchronize wallpaper colors |
| `island-wallpaper-apply-colors` | Apply generated colors |

## Screenshot Utility

Take screenshots using:

```bash
screenshot
```

The screenshot utility uses Grim, Slurp, Satty, and wl-clipboard.

## Requirements

The current primary development environment is Arch Linux.

Some components may require additional setup on other distributions.

## Backups

Before replacing existing configurations, the installer creates timestamped backups.

Example:

```text
~/.config/hypr.backup.YYYYMMDD-HHMMSS
```

## License

Personal configuration repository. Use, modify, and adapt as needed.
