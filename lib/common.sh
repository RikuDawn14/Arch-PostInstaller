#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Common Functions
# ==========================================

# ==========================================
# Logging Functions
# ==========================================

timestamp() {
    date '+%Y-%m-%d %H:%M:%S'
}

log_message() {
    local level="$1"
    local message="$2"

    printf '[%s] [%s] %s\n' "$(timestamp)" "$level" "$message"
}

log_info() {
    log_message "INFO" "$1"
}

log_success() {
    log_message "SUCCESS" "$1"
}

log_warning() {
    log_message "WARNING" "$1" >&2
}

log_error() {
    log_message "ERROR" "$1" >&2
}

init_logging() {
    local log_dir="$1"
    local log_file="$2"

    mkdir -p "$log_dir" || return 1
    touch "${log_dir}/${log_file}" || return 1

    exec > >(tee -a "${log_dir}/${log_file}") 2>&1
}

#====================================
# Command Execution
#====================================

run_command() {
    if [[ "$DRY_RUN" == true ]]; then
        printf '[DRY-RUN] Would run:'
        printf ' %q' "$@"
        printf '\n'
        return 0
    fi

    "$@"
}

# ==========================================
# User Confirmation
# ==========================================

confirm_action() {
    local prompt="$1"
    local response

    if [[ "$REQUIRE_CONFIRMATION" != true ]]; then
        log_info "Confirmation disabled. Automatically approving: $prompt"
        return 0
    fi

    printf '%s [y/N]: ' "$prompt"

    if ! read -r response; then
        log_warning "Unable to read confirmation. Defaulting to no."
        return 1
    fi

    case "$response" in 
        [yY]|[yY][eE][sS])
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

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
    log_info "Starting AUR package installation"

    if ! load_package_manifest "$AUR_PACKAGES_FILE"; then
        log_error "Unable to load AUR package manifest"
        return 1
    fi

    if [[ ${#PACKAGE_LIST[@]} -eq 0 ]]; then
        log_info "No AUR packages configured"
        return 0
    fi

    if ! pacman -Q paru &>/dev/null; then
        if ! install_paru; then
            log_error "Unable to install paru"
            return 1
        fi
    fi

    if ! confirm_action "Do you want to install AUR packages?"; then
        log_warning "AUR package installation skipped"
        return 1
    fi

    if ! run_command runuser -u "$TARGET_USER" -- paru -S --needed "${PACKAGE_LIST[@]}"; then
        log_error "AUR package installation failed"
        return 1
    fi

    log_success "AUR package installation completed"
    return 0
}

#====================================
# Preflight Checks
#====================================

check_root() {
    if [[ $EUID == 0 ]]; then
        log_success "Running with root privileges"
        return 0
    else
        log_error "Root privileges are required"
        return 1
    fi
}

check_os() {
    if [[ -f /etc/os-release ]]; then
        source /etc/os-release
        if [[ "$ID" == "arch" ]]; then
            log_success "Current distro is Arch Linux"
            return 0
        else
            log_error "Current distro is [${PRETTY_NAME}]. Installer is only for Arch Linux"
            return 1
        fi
    else
        log_error "File '/etc/os-release' does not exist"
        return 1
    fi
}

check_architecture() {
    local architecture
    architecture="$(uname -m)"
    
    if [[ "${architecture}" == "x86_64" ]]; then
        log_success "Detected machine architecture: [${architecture}]"
        return 0
    else
        log_error "Machine architecture is [${architecture}]. Installer is only for [x86_64]"
        return 1
    fi
}

check_target_user() {
    
    if [[ -n "$TARGET_USER" ]] && getent passwd "$TARGET_USER" >/dev/null; then
        log_success "Target user [${TARGET_USER}] is valid"
        return 0
    else
        log_error "Target user in 'config.sh' is blank, or does not exist"
        return 1
    fi
}

get_target_home() {
    local passwd_entry
    passwd_entry="$(getent passwd "$TARGET_USER")" || {
        log_error "Could not retrieve account information for [${TARGET_USER}]"
        return 1
    }
    local username password uid gid gecos home shell
    IFS=: read -r username password uid gid gecos home shell <<< "$passwd_entry"
    
    TARGET_HOME="$home"

    if [[ -d "$home" ]]; then
        log_success "Target home directory: [${TARGET_HOME}]"
        return 0
    else
        log_error "Home directory [${TARGET_HOME}] does not exist"
        return 1
    fi
}

check_target_home_permissions() {
    local home_owner
    home_owner="$(stat -c '%U' "$TARGET_HOME")" || {
        log_error "Unable to determine owner of [${TARGET_HOME}]"
        return 1
    }

    if [[ "$home_owner" == "$TARGET_USER" ]] && runuser -u "$TARGET_USER" -- test -w "$TARGET_HOME"; then
        log_success "[${TARGET_USER}] has write permissions for [${TARGET_HOME}]"
        return 0
    else
        log_error "[${TARGET_USER}] does not have write permissions for [${TARGET_HOME}]"
        return 1
    fi
}

check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        log_success "Command [$1] found"
        return 0
    else 
        log_error "Command [$1] is missing"
        return 1
    fi
}

check_pacman_lock() {
    if [[ ! -e "/var/lib/pacman/db.lck" ]]; then
        log_success "No pacman lock"
        return 0
    else
        log_error "Pacman lock exists, please check for package operations"
        return 1
    fi
}

check_network() {
    if curl --head --silent --show-error --fail --max-time 10 https://archlinux.org/ >/dev/null; then
        log_success "Internet connection available"
        return 0
    else
        log_error "Unable to reach Arch Linux servers"
        return 1
    fi
}

run_preflight() {
    log_info "Running preflight checklist..."
    check_root || return 1

    [[ -r "$REQUIRED_COMMANDS_FILE" ]] || {
        log_error "Required commands file is missing or unreadable"
        return 1
    }

    check_os || return 1
    check_architecture || return 1
    check_target_user || return 1
    get_target_home || return 1
    check_target_home_permissions || return 1
    while IFS= read -r command || [[ -n "$command" ]]; do
        [[ -z "$command" || "$command" == \#* ]] && continue
        check_command "$command" || return 1
    done < "$REQUIRED_COMMANDS_FILE"
    check_pacman_lock || return 1
    check_network || return 1
    log_success "Preflight checklist completed"
    return 0
}
