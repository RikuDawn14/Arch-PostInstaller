#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Service Functions
# ==========================================

# ==========================================
# Service Management
# ==========================================

enable_service() {
    local service="$1"

    if [[ -z "$service" ]]; then
        log_error "No service name provided"
        return 1
    fi

    if ! systemctl cat "$service" &>/dev/null; then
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

disable_service() {
    local service="$1"

    if [[ -z "$service" ]]; then
        log_error "No service name provided"
        return 1
    fi

    if ! systemctl cat "$service" &>/dev/null; then
        log_error "Service [$service] does not exist"
        return 1
    fi

    if ! run_command systemctl disable --now "$service"; then
        log_error "Failed to disable service [$service]"
        return 1
    fi

    log_success "Service [$service] disabled and stopped"
    return 0
}

# ==========================================
# Services
# ==========================================

configure_display_manager() {
    log_info "Configuring display manager"

    if ! enable_service "${DISPLAY_MANAGER}.service"; then
        log_error "Display manager configuration failed"
        return 1
    fi

    log_success "Display manager configured"
    return 0
}

configure_firewall() {
    log_info "Configuring host firewall"

    if [[ "${ENABLE_FIREWALL}" != "true" ]]; then 
        log_info "Firewall is disabled in configuration"
        return 0
    fi

    case "${FIREWALL_BACKEND}" in
        ufw)
            if ! configure_ufw; then
                log_error "Firewall configuration failed"
                return 1
            fi
            ;;
        *)
            log_error "Unsupported firewall backend: ${FIREWALL_BACKEND}"
            return 1
            ;;
    esac

    if ! enable_service "${FIREWALL_BACKEND}.service"; then
        log_error "Firewall configuration failed"
        return 1
    fi

    log_success "Firewall configured"
    return 0
}

configure_ufw() {
    if ! run_command ufw default deny incoming; then
        log_error "Failed to set default incoming policy"
        return 1
    fi

    if ! run_command ufw default allow outgoing; then
        log_error "Failed to set default outgoing policy"
        return 1
    fi

    if ! confirm_action "Do you want to enable the UFW firewall?"; then
        log_warning "UFW activation cancelled"
        return 0
    fi

    if ! run_command ufw enable; then
        log_error "Failed to enable UFW"
        return 1
    fi

    return 0
}

configure_printing() {
    log_info "Configuring printing service"

    if [[ "${ENABLE_PRINTING}" != "true" ]]; then
        log_info "Printing is disabled in configuration"
        return 0
    fi

    if ! enable_service "cups.service"; then
        log_error "Printing configuration failed"
        return 1
    fi

    log_success "Printing service configured"
    return 0
}
