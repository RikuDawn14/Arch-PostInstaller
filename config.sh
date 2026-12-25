#=====================
# User Configuration
#=====================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

#=====================
# 1. System Identity
#=====================

# User account
TARGET_USER="rikudawn"

# System hostname
SYSTEM_HOSTNAME="Aquila"

# Regional settings
TIMEZONE="America/Los_Angeles"
LOCALE="en_US.UTF-8"
KEYBOARD_LAYOUT="us"

#=====================
# 2.Desktop Environment
#=====================

# Desktop environment
DESKTOP_ENVIRONMENT="kde"

# Display manager
DISPLAY_MANAGER="sddm"

# KDE appearance
KDE_THEME="Breeze-Dark"

# SDDM login screen theme
SDDM_THEME="Breeze"

#=====================
# 3. Shell and Terminal
#=====================

# Default shell
DEFAULT_SHELL="zsh"

# Shell prompt 
SHELL_PROMPT="starship"

# Terminal emulator
TERMINAL="ghostty"

# ==========================================
# 4. System Services
# ==========================================

# Bluetooth
ENABLE_BLUETOOTH=false

# Firewall
ENABLE_FIREWALL=true
FIREWALL_BACKEND="ufw"

# Printing
ENABLE_PRINTING=true

# ==========================================
# 5. Package Sources
# ==========================================

# Allow installation of explicitly approved AUR packages
ENABLE_AUR=true

# ==========================================
# 6. Dotfiles
# ==========================================

# Dotfiles repository
DOTFILES_REPO="https://gitea.rikudawn.com/rikudawn/dotfiles"

# Local checkout location
DOTFILES_DIR="/home/rikudawn/code/dotfiles"

# Dotfiles deployment tool
DOTFILES_MANAGER="stow"

# Dotfiles for Stow
STOW_PACKAGES=("ghostty" "nvim" "zsh" "tmux")

# Automatically deploy dotfiles
DEPLOY_DOTFILES=true

# ==========================================
# 7. Installer Behavior
# ==========================================

# Create backups before modifying existing configurations
CREATE_BACKUPS=true

# Enable installation logging
ENABLE_LOGGING=true

# Log directory
LOG_DIR="/var/log/arch-setup"

# Installation state directory
STATE_DIR="/var/lib/arch-setup/state"

# Preflight configuration commands
REQUIRED_COMMANDS_FILE="${SCRIPT_DIR}/configs/required_commands.conf"

# Enable resume support
ENABLE_RESUME=true

# Require confirmation before making changes
REQUIRE_CONFIRMATION=true

# Default to normal execution (not dry-run)
DRY_RUN=false

# Official packages
OFFICIAL_PACKAGES_FILE="${SCRIPT_DIR}/packages/official.conf"

# AUR packages
AUR_PACKAGES_FILE="${SCRIPT_DIR}/packages/aur.conf"
