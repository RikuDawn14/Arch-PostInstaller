#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Shell Configuration
# ==========================================

# ==========================================
# Default Shell Configuration
# ==========================================

configure_default_shell() {
    log_info "Configuring default shell"

    local shell_path
    shell_path="$(command -v "$DEFAULT_SHELL")"

    if [[ -z "$shell_path" ]]; then
        log_error "Shell [$DEFAULT_SHELL] is not installed"
        return 1
    fi

    if ! grep -Fxq "$shell_path" /etc/shells; then
        log_error "Shell [$shell_path] is not listed in /etc/shells"
        return 1
    fi

    if ! run_command usermod --shell "$shell_path" "$TARGET_USER"; then
        log_error "Failed to set default shell for [$TARGET_USER]"
        return 1
    fi

    log_success "Default shell set to [$DEFAULT_SHELL] for [$TARGET_USER]"
    return 0
}
