#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Common Functions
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
# Preflight checks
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
        log_error "Machine arcitecture is [${architecture}]. Installer is only for [x86_64]"
        return 1
    fi
}

check_target_user() {
    
    if [[ -n "$TARGET_USER" ]] && getent passwd "$TARGET_USER" >/dev/null; then
        log_success "Target User [${TARGET_USER}] is valid"
        return 0
    else
        log_error "Target User in 'config.sh' is blank, or does not exist"
        return 1
    fi
}

get_target_home() {
    local passwd_entry
    passwd_entry="$(getent passwd "$TARGET_USER")" || {
        log_error "Could not retrieve account information for [${TARGET_USER}]"
        return 1
    }

    IFS=: read -r username password uid gid gecos home shell <<< "$passwd_entry"
    
    TARGET_HOME="$home"

    if [[ -d "$home" ]]; then
        log_success "Target home directory: [${TARGET_HOME}]"
        return 0
    else
        log_error "Home dirsctory [${TARGET_HOME}] does not exist"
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
