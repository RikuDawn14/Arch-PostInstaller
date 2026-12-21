#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Service Functions
# ==========================================

# ==========================================
# Service Management
# ==========================================

enable_service() {
    local service="$1"

    if ! systemctl list-unit-files "$service" &>/dev/null; then
        log_error "Service [$service] does not exist"
        return 1
    fi

    if ! run_command systemctl enable --now "$service"; then
        log_error "Failed to enable service [$service]"
        return 1
    fi

    log_success "Service [$service] enabled and started"
    return 0
}
