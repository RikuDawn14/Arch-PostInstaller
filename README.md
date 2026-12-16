# Arch-PostInstaller

A personal post-installation automation project for **Arch Linux**.

Arch-PostInstaller is a collection of Bash scripts designed to automate the configuration and setup of my Arch Linux systems after a fresh installation.

The project is built around a clean, vanilla Arch Linux installation, with inspiration drawn from other desktop environments and configurations found in distributions.

The primary goal is to automate my own system setup, keep configurations consistent, and make rebuilding or configuring a system less tedious.

This repository is public, so others are welcome to explore the scripts, borrow ideas, or adapt the project to their own needs. However, it is developed for my personal environment and is not intended to be a universal or plug-and-play Arch Linux installer.

## Project Goals

- **Vanilla Arch Linux:** Build on a clean Arch installation rather than relying on an Arch-based distribution.
- **Automation:** Reduce repetitive configuration and installation tasks.
- **Modularity:** Keep scripts organized by function and purpose.
- **Consistency:** Maintain a consistent system configuration across installations.
- **Maintainability:** Use reusable Bash functions and clearly organized scripts.
- **Safety:** Include validation, logging, and safeguards to reduce the risk of unintended system changes.

## Features

The project is being developed around a modular installation framework.

### Core Framework

- Centralized configuration.
- Shared Bash functions.
- System and user environment validation.
- Preflight checks before making system changes.
- Timestamped logging with severity levels.
- Root and target-user handling.
- Error handling and execution safeguards.

### Planned Functionality

The following areas are intended to be covered as development progresses:

- System configuration and initialization.
- Package installation and management.
- Desktop environment and application setup.
- Shell and terminal configuration.
- Development tools and utilities.
- Personal configurations and dotfiles.
- Hardware-specific configuration.

*Features listed as planned are not necessarily implemented.*

## Requirements

- A working vanilla Arch Linux installation.
- Bash.
- Pacman.
- Root privileges for system-level configuration.
- A regular user account for user-level configuration.

Individual scripts may have additional dependencies.

## Usage

This project is primarily developed for my own systems.

Before running any scripts, review the source code and configuration to understand what changes will be made to your system.

Clone the repository:

```bash
git clone https://github.com/RikuDawn14/Arch-PostInstaller.git
cd Arch-PostInstaller
```

Review the configuration:

```bash
vim config.sh
```

Execution instructions will be expanded as the installation framework and modules mature.

**Warning:** Scripts in this repository are intended for my personal environment. Do not execute them without first reviewing their contents and adjusting configuration to suit your system.

## Project Structure

```text
Arch-PostInstaller/
├── install.sh
├── config.sh
├── lib/
│   └── common.sh
└── ...
```

| File / Directory | Description |
|---|---|
| `install.sh` | Main installation script and execution entry point. |
| `config.sh` | Central configuration for the installation process. |
| `lib/` | Shared functions and supporting framework components. |

The project structure will evolve as additional functionality is implemented.

## Design Philosophy

This is a personal project, and its development prioritizes my own workflow and system requirements.

Some design decisions may be specific to my hardware, software preferences, or existing configuration.

The project aims to remain:

- **Simple:** Avoid unnecessary dependencies and complexity.
- **Modular:** Keep related functionality organized and separate.
- **Transparent:** Make it clear what each script does.
- **Maintainable:** Prefer straightforward Bash and reusable functions.
- **Safe:** Validate prerequisites and handle errors appropriately.

While the scripts may be useful to others, adapting them for a different environment may require changes to configuration, package selections, and installation logic.

## Development Status

This project is actively under development.

The initial focus is establishing the core framework, shared functionality, and system validation before expanding into additional installation and configuration modules.

Functionality and documentation will be updated as the project develops.

## License

This project is licensed under the [MIT License](LICENSE).

You are welcome to use, modify, and distribute the code in accordance with the license terms.
