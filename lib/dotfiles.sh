#!/usr/bin/env bash

# ==========================================
# Arch-PostInstaller - Dotfiles Configuration
# ==========================================

# ==========================================
# Dotfiles Repository Management
# ==========================================

validate_dotfiles_repo() {
    log_info "Checking configured dotfiles repository"

    if [[ -z "$DOTFILES_REPO" ]]; then
        log_error "Missing or no dotfiles repository configured"
        return 1
    fi

    if ! git ls-remote "$DOTFILES_REPO" >/dev/null; then
        log_error "Unable to access configured dotfiles repository"
        return 1
    fi

    log_success "Dotfiles repository validated"
    return 0
}

clone_dotfiles_dir() {
    local code_dir

    log_info "Checking dotfile directory"

    if [[ -z "$DOTFILES_DIR" ]]; then
        log_error "Missing or no configured dotfile directory"
        return 1
    fi
    
    if [[ "$DOTFILES_DIR" != /* ]]; then
        log_error "Dotfiles directory must be an absolute path"
        return 1
    fi

    code_dir="${DOTFILES_DIR%/*}"
    
    if [[ -d "${DOTFILES_DIR}/.git" ]]; then
        log_info "Existing dotfile repository found"
        return 0
    elif [[ -d "$DOTFILES_DIR" ]]; then
        log_error "There is an existing directory at [${DOTFILES_DIR}] but is not a git repository"
        return 1
    else
        if [[ "$DRY_RUN" == true ]]; then
            log_info "DRY-RUN: dotfiles repository clone would be performed"
            return 0
        fi
        
        if ! run_command runuser -u "$TARGET_USER" -- mkdir -p "$code_dir"; then
            log_error "Unable to make coding directory [$code_dir]"
            return 1
        fi

        if ! run_command runuser -u "$TARGET_USER" -- git clone \
            "$DOTFILES_REPO" "$DOTFILES_DIR"; then
            log_error "Failed to clone dotfiles repository"
            return 1
        fi
    fi

    log_success "Dotfile repository cloned to [$DOTFILES_DIR]"
    return 0
}



# ==========================================
# Dotfiles Deployment
# ==========================================

# ==========================================
# Dotfiles Verification
# ==========================================
