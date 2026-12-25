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

deploy_dotfiles() {
    log_info "Starting dotfile deployment"

    case "$DOTFILES_MANAGER" in 
        stow)
            if ! stow_deploy; then
                log_error "Stow deployment of dotfiles failed"
                return 1
            fi
            ;;
        *)
            log_error "No valid dotfile manager configured"
            return 1
            ;;
    esac

    log_success "Dotfile deployment completed"
    return 0
}

stow_deploy() {
    log_info "Deploying dotfiles using GNU Stow"

    if ! command -v stow &>/dev/null; then 
        log_error "GNU Stow not installed"
        return 1
    fi

    if [[ ! -d "$DOTFILES_DIR" ]]; then
        log_error "Dotfiles directory does not exist"
        return 1
    fi

    if [[ ${#STOW_PACKAGES[@]} -eq 0 ]]; then
        log_error "No Stow packages configured"
        return 1
    fi

    for i in "${STOW_PACKAGES[@]}"; do
        if [[ ! -d "${DOTFILES_DIR}/${i}" ]]; then
            log_error "No dotfiles for ${i}"
            return 1
        fi

        if ! remove_dotfile_conflicts "$i"; then
            return 1
        fi
         
        if ! run_command runuser -u "$TARGET_USER" -- stow \
                --dir="$DOTFILES_DIR" \
                --target="$TARGET_HOME" \
                "$i"; then
            log_error "Failed to deploy Stow package [$i]"
            return 1
        fi

        log_success "Deployed Stow package [$i]"
    done
}

remove_dotfile_conflicts() {
    local package="$1"
    local package_dir="${DOTFILES_DIR}/${package}"
    local source_file
    local relative_path
    local target_file

    log_info "Checking for existing files in Stow package [${package}]"

    while IFS= read -r -d '' source_file; do
        relative_path="${source_file#"${package_dir}/"}"

        target_file="${TARGET_HOME}/${relative_path}"

        if [[ ! -e "$target_file" && ! -L "$target_file" ]]; then
            continue
        fi

        if [[ -d "$target_file" && ! -L "$target_file" ]]; then
            log_error "Directory conflict detected at [${target_file}]"
            return 1
        fi

        log_warning "Removing existing file [${target_file}]"

        if ! run_command runuser -u "$TARGET_USER" -- rm -- "$target_file"; then
            log_error "Failed to remove conflicting file [${target_file}]"
            return 1
        fi

    done < <(find "$package_dir" \( -type f -o -type l \) -print0)

    log_success "Conflict check completed for Stow package [${package}]"
    return 0
}

# ==========================================
# Dotfiles Verification
# ==========================================
