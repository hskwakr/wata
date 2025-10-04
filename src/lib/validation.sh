#!/bin/bash
# Input validation functions for wata
# Version: 1.0.0

# タスク名の検証
validate_task_name() {
    local task_name="$1"
    
    # 空文字チェック
    if [[ -z "$task_name" ]]; then
        error "Task name cannot be empty"
        return 1
    fi
    
    # 長さチェック
    if [[ ${#task_name} -gt 64 ]]; then
        error "Task name too long (max 64 characters): $task_name"
        return 1
    fi
    
    # パターンチェック（小文字英数字とハイフンのみ）
    if ! [[ "$task_name" =~ ^[a-z0-9-]+$ ]]; then
        error "Task name must contain only lowercase letters, numbers, and hyphens: $task_name"
        return 1
    fi
    
    # ハイフンで始まらないかチェック
    if [[ "$task_name" =~ ^- ]]; then
        error "Task name cannot start with hyphen: $task_name"
        return 1
    fi
    
    # ハイフンで終わらないかチェック
    if [[ "$task_name" =~ -$ ]]; then
        error "Task name cannot end with hyphen: $task_name"
        return 1
    fi
    
    # 連続するハイフンをチェック
    if [[ "$task_name" =~ -- ]]; then
        error "Task name cannot contain consecutive hyphens: $task_name"
        return 1
    fi
    
    return 0
}

# リポジトリ名の検証
validate_repo_name() {
    local repo_name="$1"
    
    # 空文字チェック
    if [[ -z "$repo_name" ]]; then
        error "Repository name cannot be empty"
        return 1
    fi
    
    # 長さチェック
    if [[ ${#repo_name} -gt 100 ]]; then
        error "Repository name too long (max 100 characters): $repo_name"
        return 1
    fi
    
    # 危険な文字のチェック
    if [[ "$repo_name" =~ [^a-zA-Z0-9._-] ]]; then
        error "Repository name contains invalid characters: $repo_name"
        return 1
    fi
    
    return 0
}

# パスの検証
validate_path() {
    local path="$1"
    local path_type="${2:-path}"
    
    # 空文字チェック
    if [[ -z "$path" ]]; then
        error "$path_type cannot be empty"
        return 1
    fi
    
    # 絶対パスチェック
    if [[ "$path" != /* ]]; then
        error "$path_type must be an absolute path: $path"
        return 1
    fi
    
    # パスの長さチェック
    if [[ ${#path} -gt 4096 ]]; then
        error "$path_type too long (max 4096 characters): $path"
        return 1
    fi
    
    return 0
}

# ブランチ名の検証
validate_branch_name() {
    local branch_name="$1"
    
    # 空文字チェック
    if [[ -z "$branch_name" ]]; then
        error "Branch name cannot be empty"
        return 1
    fi
    
    # 長さチェック
    if [[ ${#branch_name} -gt 255 ]]; then
        error "Branch name too long (max 255 characters): $branch_name"
        return 1
    fi
    
    # Gitブランチ名の制約チェック
    if [[ "$branch_name" =~ ^\. ]]; then
        error "Branch name cannot start with dot: $branch_name"
        return 1
    fi
    
    if [[ "$branch_name" =~ \.\. ]]; then
        error "Branch name cannot contain consecutive dots: $branch_name"
        return 1
    fi
    
    if [[ "$branch_name" =~ /\. ]]; then
        error "Branch name cannot contain '/.': $branch_name"
        return 1
    fi
    
    if [[ "$branch_name" =~ \.$ ]]; then
        error "Branch name cannot end with dot: $branch_name"
        return 1
    fi
    
    if [[ "$branch_name" =~ @\{ ]]; then
        error "Branch name cannot contain '@{': $branch_name"
        return 1
    fi
    
    if [[ "$branch_name" =~ \s ]]; then
        error "Branch name cannot contain spaces: $branch_name"
        return 1
    fi
    
    return 0
}

# tmuxセッション名の検証
validate_session_name() {
    local session_name="$1"
    
    # 空文字チェック
    if [[ -z "$session_name" ]]; then
        error "Session name cannot be empty"
        return 1
    fi
    
    # 長さチェック
    if [[ ${#session_name} -gt 200 ]]; then
        error "Session name too long (max 200 characters): $session_name"
        return 1
    fi
    
    # tmuxセッション名の制約チェック
    if [[ "$session_name" =~ ^[^a-zA-Z0-9] ]]; then
        error "Session name must start with alphanumeric character: $session_name"
        return 1
    fi
    
    if [[ "$session_name" =~ [^a-zA-Z0-9._-] ]]; then
        error "Session name contains invalid characters: $session_name"
        return 1
    fi
    
    return 0
}

# 数値の検証
validate_number() {
    local num="$1"
    local min="${2:-0}"
    local max="${3:-2147483647}"
    local name="${4:-number}"
    
    # 空文字チェック
    if [[ -z "$num" ]]; then
        error "$name cannot be empty"
        return 1
    fi
    
    # 数値チェック
    if ! [[ "$num" =~ ^[0-9]+$ ]]; then
        error "$name must be a positive integer: $num"
        return 1
    fi
    
    # 範囲チェック
    if [[ $num -lt $min ]]; then
        error "$name must be at least $min: $num"
        return 1
    fi
    
    if [[ $num -gt $max ]]; then
        error "$name must be at most $max: $num"
        return 1
    fi
    
    return 0
}

# ブール値の検証
validate_boolean() {
    local value="$1"
    local name="${2:-boolean}"
    
    case "$value" in
        true|false|1|0|yes|no|on|off)
            return 0
            ;;
        *)
            error "$name must be a boolean value: $value"
            return 1
            ;;
    esac
}

# オプション値の検証
validate_option() {
    local value="$1"
    local valid_values="$2"
    local name="${3:-option}"
    
    # 有効な値のリストを配列に分割
    IFS=',' read -ra VALID_ARRAY <<< "$valid_values"
    
    for valid_value in "${VALID_ARRAY[@]}"; do
        if [[ "$value" == "$valid_value" ]]; then
            return 0
        fi
    done
    
    error "$name must be one of: $valid_values (got: $value)"
    return 1
}

# ファイル拡張子の検証
validate_file_extension() {
    local file="$1"
    local valid_extensions="$2"
    local name="${3:-file}"
    
    # 拡張子を取得
    local extension="${file##*.}"
    
    # 有効な拡張子のリストを配列に分割
    IFS=',' read -ra EXT_ARRAY <<< "$valid_extensions"
    
    for valid_ext in "${EXT_ARRAY[@]}"; do
        if [[ "$extension" == "$valid_ext" ]]; then
            return 0
        fi
    done
    
    error "$name must have one of these extensions: $valid_extensions (got: $extension)"
    return 1
}

# 複合検証：タスク名とリポジトリ名の組み合わせ
validate_task_repo_combo() {
    local task_name="$1"
    local repo_name="$2"
    
    # 個別検証
    validate_task_name "$task_name" || return 1
    validate_repo_name "$repo_name" || return 1
    
    # 組み合わせ検証
    local session_name="${repo_name}/${task_name}"
    validate_session_name "$session_name" || return 1
    
    return 0
}

# 検証結果の表示
show_validation_errors() {
    local errors=("$@")
    
    if [[ ${#errors[@]} -gt 0 ]]; then
        error "Validation failed:"
        for err in "${errors[@]}"; do
            echo "  - $err" >&2
        done
        return 1
    fi
    
    return 0
}
