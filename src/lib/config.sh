#!/bin/bash
# Configuration management for wata
# Version: 1.0.0

# 設定ファイルのパス
CONFIG_FILE="${HOME}/.wt.config.yaml"

# デフォルト設定
DEFAULT_WT_DIR="${HOME}/.wt"
DEFAULT_LOG_LEVEL="info"

# 設定の読み込み
load_config() {
    local config_file="$1"
    
    # 設定ファイルが存在しない場合はデフォルト設定を使用
    if [[ ! -f "$config_file" ]]; then
        debug "Config file not found, using defaults: $config_file"
        set_default_config
        return 0
    fi
    
    # YAMLファイルの構文チェック
    if ! yq eval . "$config_file" >/dev/null 2>&1; then
        error "Invalid YAML syntax in config file: $config_file"
        set_default_config
        return 1
    fi
    
    # 設定の読み込み
    local wt_dir
    wt_dir=$(yq eval '.wt_dir // ""' "$config_file" 2>/dev/null || echo "")
    
    if [[ -n "$wt_dir" ]]; then
        WT_DIR="$wt_dir"
    else
        WT_DIR="$DEFAULT_WT_DIR"
    fi
    
    # 設定の検証
    validate_config || return 1
    
    info "Configuration loaded from: $config_file"
    debug "WT_DIR: $WT_DIR"
    
    return 0
}

# デフォルト設定の設定
set_default_config() {
    WT_DIR="$DEFAULT_WT_DIR"
    LOG_LEVEL="$DEFAULT_LOG_LEVEL"
    
    debug "Using default configuration"
    debug "WT_DIR: $WT_DIR"
    debug "LOG_LEVEL: $LOG_LEVEL"
}

# 設定の検証
validate_config() {
    local errors=()
    
    # WT_DIRの検証
    if [[ -z "$WT_DIR" ]]; then
        errors+=("WT_DIR cannot be empty")
    elif [[ ! "$WT_DIR" =~ ^/ ]]; then
        errors+=("WT_DIR must be an absolute path: $WT_DIR")
    elif [[ ${#WT_DIR} -gt 4096 ]]; then
        errors+=("WT_DIR too long (max 4096 characters): $WT_DIR")
    fi
    
    # エラーがある場合は表示
    if [[ ${#errors[@]} -gt 0 ]]; then
        error "Configuration validation failed:"
        for err in "${errors[@]}"; do
            echo "  - $err" >&2
        done
        return 1
    fi
    
    return 0
}

# 設定の表示
show_config() {
    echo "Current Configuration:"
    echo "  WT_DIR: $WT_DIR"
    echo "  LOG_LEVEL: $LOG_LEVEL"
    echo "  CONFIG_FILE: $CONFIG_FILE"
}

# デフォルト設定ファイルの作成
create_default_config() {
    local config_file="$1"
    local force="${2:-false}"
    
    # 既存ファイルのチェック
    if [[ -f "$config_file" && "$force" != "true" ]]; then
        error "Config file already exists: $config_file"
        error "Use --force to overwrite"
        return 1
    fi
    
    # ディレクトリの作成
    local config_dir
    config_dir="$(dirname "$config_file")"
    if [[ ! -d "$config_dir" ]]; then
        mkdir -p "$config_dir" || {
            error "Failed to create config directory: $config_dir"
            return 1
        }
    fi
    
    # デフォルト設定ファイルの作成
    cat > "$config_file" << EOF
# wata Configuration File
# Version: 1.0.0

# Worktree base directory
wt_dir: $DEFAULT_WT_DIR

# Log level (error, warning, info, debug)
log_level: $DEFAULT_LOG_LEVEL
EOF
    
    if [[ $? -eq 0 ]]; then
        info "Default config file created: $config_file"
        return 0
    else
        error "Failed to create config file: $config_file"
        return 1
    fi
}

# 設定の初期化
init_config() {
    local force="${1:-false}"
    
    # 設定ファイルの作成
    create_default_config "$CONFIG_FILE" "$force" || return 1
    
    # 設定の読み込み
    load_config "$CONFIG_FILE" || return 1
    
    # ワークツリーディレクトリの作成
    create_wt_directory || return 1
    
    info "Configuration initialized successfully"
    return 0
}

# ワークツリーディレクトリの作成
create_wt_directory() {
    if [[ ! -d "$WT_DIR" ]]; then
        mkdir -p "$WT_DIR" || {
            error "Failed to create worktree directory: $WT_DIR"
            return 1
        }
        info "Created worktree directory: $WT_DIR"
    fi
    
    # ディレクトリの権限確認
    if [[ ! -w "$WT_DIR" ]]; then
        error "Worktree directory is not writable: $WT_DIR"
        return 1
    fi
    
    return 0
}

# 設定のリセット
reset_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        rm "$CONFIG_FILE" || {
            error "Failed to remove config file: $CONFIG_FILE"
            return 1
        }
        info "Config file removed: $CONFIG_FILE"
    fi
    
    set_default_config
    info "Configuration reset to defaults"
    return 0
}

# 設定のバックアップ
backup_config() {
    local backup_file="${CONFIG_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
    
    if [[ -f "$CONFIG_FILE" ]]; then
        cp "$CONFIG_FILE" "$backup_file" || {
            error "Failed to backup config file: $CONFIG_FILE"
            return 1
        }
        info "Config file backed up to: $backup_file"
    else
        warning "No config file to backup: $CONFIG_FILE"
    fi
    
    return 0
}

# 設定の復元
restore_config() {
    local backup_file="$1"
    
    if [[ ! -f "$backup_file" ]]; then
        error "Backup file not found: $backup_file"
        return 1
    fi
    
    cp "$backup_file" "$CONFIG_FILE" || {
        error "Failed to restore config file: $backup_file"
        return 1
    }
    
    info "Config file restored from: $backup_file"
    return 0
}

# 設定の検証（詳細）
validate_config_detailed() {
    local errors=()
    local warnings=()
    
    # 基本検証
    validate_config || return 1
    
    # ディレクトリの存在確認
    if [[ ! -d "$WT_DIR" ]]; then
        warnings+=("Worktree directory does not exist: $WT_DIR")
    fi
    
    # ディレクトリの権限確認
    if [[ -d "$WT_DIR" && ! -w "$WT_DIR" ]]; then
        errors+=("Worktree directory is not writable: $WT_DIR")
    fi
    
    # ディスク容量の確認
    if [[ -d "$WT_DIR" ]]; then
        local available_space
        available_space=$(df "$WT_DIR" | awk 'NR==2 {print $4}')
        if [[ $available_space -lt 1048576 ]]; then  # 1GB未満
            warnings+=("Low disk space in worktree directory: $available_space KB")
        fi
    fi
    
    # 警告の表示
    if [[ ${#warnings[@]} -gt 0 ]]; then
        warning "Configuration warnings:"
        for warn in "${warnings[@]}"; do
            echo "  - $warn" >&2
        done
    fi
    
    # エラーの表示
    if [[ ${#errors[@]} -gt 0 ]]; then
        error "Configuration errors:"
        for err in "${errors[@]}"; do
            echo "  - $err" >&2
        done
        return 1
    fi
    
    return 0
}

# 設定の更新
update_config() {
    local key="$1"
    local value="$2"
    
    # 設定ファイルが存在しない場合は作成
    if [[ ! -f "$CONFIG_FILE" ]]; then
        create_default_config "$CONFIG_FILE" || return 1
    fi
    
    # 設定の更新
    case "$key" in
        wt_dir)
            yq eval ".wt_dir = \"$value\"" -i "$CONFIG_FILE" || {
                error "Failed to update wt_dir in config file"
                return 1
            }
            ;;
        log_level)
            yq eval ".log_level = \"$value\"" -i "$CONFIG_FILE" || {
                error "Failed to update log_level in config file"
                return 1
            }
            ;;
        *)
            error "Unknown config key: $key"
            return 1
            ;;
    esac
    
    info "Configuration updated: $key = $value"
    return 0
}
