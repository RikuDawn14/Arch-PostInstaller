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
