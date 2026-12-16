#=====================
# User Configuration
#=====================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

#=====================
# 1.System Identity
#=====================

# User account
TARGET_USER="rikudawn"

# System hostname
SYSTEM_HOSTNAME="Aquila"

# Regional settings
TIMEZONE="America/Los_Angeles"
LOCALE="en_US.utf-8"
KEYBOARD_LAYOUT="us"

#=====================
# 2.Desktop Enviroment
#=====================

# Desktop enviroment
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

# Zsh plugins
ZSH_AUTOSUGGESTIONS=true
ZSH_SYNTAX_HIGHLIGHTING=true

# Additional command-line tools
INSTALL_FZF=true
INSTALL_ZOXIDE=true

# ==========================================
# 4. Hardware Support
# ==========================================

# Graphics support
INSTALL_AMD_GRAPHICS=true

# CPU microcode
INSTALL_CPU_MICROCODE=true

# ==========================================
# 5. System Services
# ==========================================

# Networking
NETWORK_MANAGER="NetworkManager"

# Audio
AUDIO_SYSTEM="pipewire"

# Bluetooth
ENABLE_BLUETOOTH=false

# Firewall
ENABLE_FIREWALL=true
FIREWALL_BACKEND="ufw"

# Printing
ENABLE_PRINTING=true

# ==========================================
# 6. Development Tools
# ==========================================

# Version control
INSTALL_GIT=true

# Editor
INSTALL_NEOVIM=true

# Programming languages
INSTALL_PYTHON=true

# Development utilities
INSTALL_BASE_DEVEL=true
INSTALL_CMAKE=true
INSTALL_GDB=true

# ==========================================
# 7. Multimedia
# ==========================================

# Media playback
INSTALL_VLC=true

# Image editing
INSTALL_GIMP=true

# Video processing
INSTALL_FFMPEG=true
INSTALL_HANDBRAKE=true
INSTALL_MAKEMKV=true

# Music library management
INSTALL_PICARD=true

# ==========================================
# 8. Package Sources
# ==========================================

# Allow installation of explicitly approved AUR packages
ENABLE_AUR=true

# ==========================================
# 9. Dotfiles
# ==========================================

# Dotfiles repository
DOTFILES_REPO="https://gitea.rikudawn.com/rikudawn/dotfiles"

# Local checkout location
DOTFILES_DIR="/home/rikudawn/code/dotfiles"

# Dotfiles deployment tool
DOTFILES_MANAGER="stow"

# Automatically deploy dotfiles
DEPLOY_DOTFILES=true

# ==========================================
# 10. Installer Behavior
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

# Offical packages
OFFICIAL_PACKAGES_FILE="${SCRIPT_DIR}/packages/official.conf"

# AUR packages
AUR_PACKAGES_FILE="${SCRIPT_DIR}/packages/aur.conf"
