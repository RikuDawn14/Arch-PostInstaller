#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Installation Script
# ==========================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

# Load user configuration
source "${SCRIPT_DIR}/config.sh"

# Load common functions
source "${SCRIPT_DIR}/lib/common.sh"

# Load preflight functions
source "${SCRIPT_DIR}/lib/preflight.sh"

# Load package installation functions
source "${SCRIPT_DIR}/lib/packages.sh"

# Load service configuration functions
source "${SCRIPT_DIR}/lib/services.sh"

# Load dotfiles configuration functions
source "${SCRIPT_DIR}/lib/dotfiles.sh"

# ==========================================
# Command-Line Arguments
# ==========================================

show_help() {
    cat << EOF
Arch-PostInstaller

Usage:
    sudo ./install.sh [OPTIONS]

Options:
    --dry-run       Preview actions without making changes
    --help          Display this help message

EOF
}

parse_arguments() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run)
                DRY_RUN="true"
                shift
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                printf "Unknown option: %s\n" "$1" >&2
                return 1
                ;;
        esac
    done
}

if ! parse_arguments "$@"; then
    exit 1
fi

if [[ "$EUID" -ne 0 ]]; then
    printf "Error: This installer must be run as root.\n" >&2
    exit 1
fi

# ==========================================
# Initialize Logging
# ==========================================

LOG_FILE="arch-setup-$(date '+%Y%m%d-%H%M%S').log"

init_logging "$LOG_DIR" "$LOG_FILE"

log_info "Arch-PostInstaller starting"

# ==========================================
# Preflight Checks
# ==========================================

if ! run_preflight; then
    log_error "Preflight failed. Installer cannot continue."
    exit 1
fi

log_success "All preflight checks passed"

# ==========================================
# Official Package Installation
# ==========================================

log_info "Starting official package installation"

if confirm_action "Do you want to update the system?"; then
    if ! run_command pacman -Syu; then
        log_error "System update failed"
        exit 1
    fi
else
    log_warning "System update skipped"
fi

if ! load_package_manifest "$OFFICIAL_PACKAGES_FILE"; then
    log_error "Unable to load official package manifest"
    exit 1
fi

if confirm_action "Do you want to install official packages?"; then
    if ! install_packages "${PACKAGE_LIST[@]}"; then
        log_error "Official package installation failed"
        exit 1
    fi
else
    log_warning "Official package installation skipped"
fi

log_success "Official package installation completed"

# ==========================================
# AUR Package Installation
# ==========================================

log_info "Starting AUR package installation"

if [[ "$ENABLE_AUR" != "true" ]]; then
    log_info "AUR is not enabled in configurations. Skipping AUR package installation."
else
    if ! load_package_manifest "$AUR_PACKAGES_FILE"; then
        log_error "Unable to load AUR package manifest"
        exit 1
    fi

    if confirm_action "Do you want to install AUR packages?"; then
        if ! install_aur_packages "${PACKAGE_LIST[@]}"; then
            exit 1
        fi
    else
        log_warning "AUR package installation skipped"
    fi

    log_success "AUR package installation completed"
fi

# ==========================================
# System Service Configuration
# ==========================================

log_info "Starting system service configuration"

if ! configure_display_manager; then
    exit 1
fi

if ! configure_firewall; then
    exit 1
fi

if ! configure_printing; then
    exit 1
fi

log_success "System service configuration completed"

# ==========================================
# Dotfiles configuration
# ==========================================

log_info "Starting dotfile configuration"

if [[ "$DEPLOY_DOTFILES" != "true" ]]; then
    log_info "[DEPLOY_DOTFILES] is not true. Skipping dotfile configuration"
else 
    if ! validate_dotfiles_repo; then
        exit 1
    fi

    if ! clone_dotfiles_dir; then
        exit 1
    fi

    log_success "Dotfile configuration completed"

    if ! deploy_dotfiles; then
        exit 1
    fi
fi

# ==========================================
# Installation Complete
# ==========================================

log_success "Arch-PostInstaller completed successfully"
exit 0
