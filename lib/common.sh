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
