# wata - Git Worktree & Tmux Task Manager

**Version**: 1.0.0  
**Date**: 2025-01-27

## Overview

`wata` is a CLI tool that automatically manages Git worktrees and tmux sessions for task-based development. It allows you to create isolated development environments for different tasks while maintaining a clean and organized workflow.

## Features

- **Automatic Worktree Management**: Creates and manages Git worktrees for each task
- **Tmux Session Integration**: Automatically creates and manages tmux sessions
- **Task-based Organization**: Each task gets its own isolated environment
- **Flexible Configuration**: YAML-based configuration with sensible defaults
- **POSIX Compatibility**: Works on Linux, macOS, and other POSIX-compliant systems
- **Comprehensive Error Handling**: Detailed error messages and exit codes

## Installation

### Prerequisites

- **Git**: 2.0+ (worktree functionality required)
- **tmux**: 2.0+ (session management required)
- **yq**: 4.0+ (YAML parsing)
- **bash**: 4.0+ (script execution)

### Quick Install

```bash
# Download and install
curl -L https://github.com/your-org/wata/releases/latest/download/wata -o /usr/local/bin/wata
chmod +x /usr/local/bin/wata
```

### From Source

```bash
# Clone repository
git clone https://github.com/your-org/wata.git
cd wata

# Build and install
make install
```

## Quick Start

### 1. Initialize Configuration

```bash
# Create default configuration
wata config init
```

### 2. Start a New Task

```bash
# Create a new task
wata start feature-auth

# Create from specific branch
wata start bug-fix-123 --base main

# Reuse existing worktree
wata start feature-ui --reuse
```

### 3. Work with Tasks

```bash
# Attach to existing task
wata attach feature-auth

# List all tasks
wata list

# Stop a task
wata stop feature-auth
```

## Usage

### Commands

#### `wata start <task_name> [options]`

Creates a new worktree and tmux session for a task.

**Options:**
- `--base <branch>`: Base branch for worktree creation (default: current branch)
- `--reuse`: Reuse existing worktree (no prompt)
- `--recreate`: Remove existing worktree and create new one (no prompt)

**Examples:**
```bash
wata start feature-auth
wata start bug-fix-123 --base main
wata start feature-ui --reuse
wata start feature-api --recreate
```

#### `wata attach <task_name>`

Attaches to an existing tmux session.

**Examples:**
```bash
wata attach feature-auth
wata attach bug-fix-123
```

#### `wata stop <task_name>`

Stops a tmux session.

**Examples:**
```bash
wata stop feature-auth
wata stop bug-fix-123
```

#### `wata list [options]`

Lists managed tasks.

**Options:**
- `--json`: Output in JSON format
- `--active`: Show only active tasks

**Examples:**
```bash
wata list
wata list --json
wata list --active
```

#### `wata config <subcommand>`

Manages configuration.

**Subcommands:**
- `show`: Show current configuration
- `init`: Initialize default configuration

**Examples:**
```bash
wata config show
wata config init
wata config init --force
```

### Global Options

- `-h, --help`: Show help message
- `-v, --version`: Show version information
- `--verbose`: Enable verbose logging

## Configuration

### Configuration File

The configuration file is located at `~/.wt.config.yaml` and uses YAML format.

**Default Configuration:**
```yaml
# Worktree base directory
wt_dir: $HOME/.wt

# Log level (error, warning, info, debug)
log_level: info
```

**Custom Configuration:**
```yaml
# Custom worktree directory
wt_dir: /data/development/worktrees

# Debug logging
log_level: debug
```

### Environment Variables

- `WT_DIR`: Override worktree base directory
- `WT_CONFIG`: Override configuration file path

## Exit Codes

| Code | Description |
|------|-------------|
| 0 | Success |
| 1 | General error |
| 2 | Invalid arguments |
| 3 | Not a git repository / Session not found |
| 4 | Tmux session name conflict |
| 5 | Worktree creation failed |
| 6 | Existing worktree state error |

## Examples

### Feature Development Workflow

```bash
# 1. Start new feature
wata start feature-user-management

# 2. Work in tmux session
# (tmux session is automatically created and attached)

# 3. Detach from session
# Ctrl+b, d

# 4. Reattach later
wata attach feature-user-management

# 5. Complete feature
wata stop feature-user-management
```

### Bug Fix Workflow

```bash
# 1. Start bug fix from main branch
wata start bug-fix-123 --base main

# 2. Fix the bug
# (work in isolated environment)

# 3. Test and commit
# (work in tmux session)

# 4. Complete fix
wata stop bug-fix-123
```

### Multiple Features

```bash
# Work on multiple features simultaneously
wata start feature-auth
wata start feature-payment
wata start feature-ui

# Switch between features
wata attach feature-auth
wata attach feature-payment
wata attach feature-ui
```

## Troubleshooting

### Common Issues

#### "Not a git repository" Error
```bash
# Make sure you're in a git repository
cd /path/to/git/repo
wata start feature-auth
```

#### "tmux session already exists" Error
```bash
# Check existing sessions
tmux list-sessions

# Manually kill session if needed
tmux kill-session -t repo-name/task-name

# Try again
wata start feature-auth
```

#### "Permission denied" Error
```bash
# Check worktree directory permissions
ls -la ~/.wt/

# Fix permissions if needed
chmod 755 ~/.wt/
```

#### Configuration Issues
```bash
# Check configuration syntax
yq eval ~/.wt.config.yaml

# Reset to defaults
rm ~/.wt.config.yaml
wata config init
```

### Debug Mode

```bash
# Enable verbose logging
wata --verbose start feature-auth
```

### Clean Up

```bash
# Remove old worktrees manually
rm -rf ~/.wt/repo-name/old-feature
```

## Development

### Building from Source

```bash
# Clone repository
git clone https://github.com/your-org/wata.git
cd wata

# Setup development environment
make setup-dev

# Build
make build

# Run tests
make test

# Install
make install
```

### Running Tests

```bash
# Run all tests
make test

# Run specific test categories
make test-unit
make test-integration
make test-contract
```

### Code Quality

```bash
# Run static analysis
make lint

# Format code
make format
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Run the test suite
6. Submit a pull request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- **Issues**: [GitHub Issues](https://github.com/your-org/wata/issues)
- **Documentation**: [Wiki](https://github.com/your-org/wata/wiki)
- **Community**: [Discussions](https://github.com/your-org/wata/discussions)

## Changelog

### Version 1.0.0 (2025-01-27)

- Initial release
- Basic worktree and tmux session management
- YAML configuration support
- Comprehensive error handling
- POSIX compatibility
- Full test coverage
