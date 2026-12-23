#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Package Installer
# ==========================================

# ==========================================
# Package Management
# ==========================================

load_package_manifest() {
    local manifest="$1"
    local package

    PACKAGE_LIST=()

    if [[ ! -f "$manifest" ]]; then
        log_error "Package manifest [$manifest] does not exist"
        return 1
    fi

    if [[ ! -r "$manifest" ]]; then
        log_error "Package manifest [$manifest] is not readable"
        return 1
    fi

    while IFS= read -r package || [[ -n "$package" ]]; do
        [[ -z "$package" || "$package" == \#* ]] && continue

        PACKAGE_LIST+=("$package")
    done < "$manifest"

    log_success "Loaded ${#PACKAGE_LIST[@]} packages from [$(basename "$manifest")]"
}

install_packages() {
    if [[ $# -eq 0 ]]; then
        log_info "No packages to install"
        return 0
    fi

    log_info "Installing packages: $*"
    run_command pacman -S --needed "$@"
}

#====================================
# AUR Managment
#====================================

install_paru() {
    local build_dir="${TARGET_HOME}/.cache/arch-postinstaller/paru"
    local build_parent="${build_dir%/*}"
    
    if command -v paru &>/dev/null; then
        log_success "paru is already installed"
        return 0
    fi

    if [[ "$DRY_RUN" == true ]]; then
        log_info "DRY-RUN: paru bootstrap would be preformed"
        return 0
    fi
    
    if [[ -z "$TARGET_HOME" || -d "$TARGET_HOME" ]]; then
        log_error "Target home directory is unavailable"
        return 1
    fi

    log_info "Preparing to install paru"

    if ! run_command install -d -o "$TARGET_USER" -g "$TARGET_USER" "$build_parent"; then
        log_error "Unable to create paru build directory"
        return 1
    fi

    if [[ -d "${build_dir}/.git" ]]; then
        log_info "Existing paru build repository found"
    elif [[ -d "$build_dir" ]]; then
        log_error "Build directory exists but is not a Git repository"
        return 1
    else
        if ! run_command runuser -u "$TARGET_USER" -- git clone \
            https://aur.archlinux.org/paru.git "$build_dir"; then
            log_error "Failed to clone paru repository"
            return 1
        fi
    fi

    log_info "paru PKGBUILD is located at ${build_dir}/PKGBUILD"

    if ! confirm_action "Have you reviewed the paru PKGBUILD and want to build it?"; then
        log_warning "paru installation skipped"
        return 1
    fi

    if ! run_command runuser -u "$TARGET_USER" -- bash -c \
        'cd "$1" && makepkg -si' _ "$build_dir"; then
        log_error "paru build or installation failed"
        return 1
    fi

    if ! pacman -Q paru &>/dev/null; then
        log_error "paru installation could not be verified"
        return 1
    fi

    log_success "paru installed successfully"
    return 0
}

install_aur_packages() {
    if [[ $# -eq 0 ]]; then
        log_info "No AUR packages configured"
        return 0
    fi

    if ! pacman -Q paru &>/dev/null; then
        if ! install_paru; then
            log_error "Unable to install paru"
            return 1
        fi
    fi

    log_info "Installing AUR packages: $*"

    if ! run_command runuser -u "$TARGET_USER" -- paru -S --needed "${PACKAGE_LIST[@]}"; then
        log_error "AUR package installation failed"
        return 1
    fi

    return 0
}
