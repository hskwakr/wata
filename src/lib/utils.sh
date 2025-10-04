#!/bin/bash
# Utility functions for wata
# Version: 1.0.0

# エラーメッセージの表示
error() {
    echo "Error: $1" >&2
}

# 警告メッセージの表示
warning() {
    echo "Warning: $1" >&2
}

# 情報メッセージの表示
info() {
    echo "Info: $1"
}

# デバッグメッセージの表示
debug() {
    if [[ "${VERBOSE:-false}" == "true" ]]; then
        echo "Debug: $1" >&2
    fi
}

# ログレベルの設定
set_log_level() {
    local level="${1:-info}"
    case "$level" in
        error)   LOG_LEVEL=1 ;;
        warning) LOG_LEVEL=2 ;;
        info)    LOG_LEVEL=3 ;;
        debug)   LOG_LEVEL=4 ;;
        *)       LOG_LEVEL=3 ;;
    esac
}

# ログ出力
log() {
    local level="$1"
    shift
    local message="$*"
    
    case "$level" in
        error)   [[ $LOG_LEVEL -ge 1 ]] && error "$message" ;;
        warning) [[ $LOG_LEVEL -ge 2 ]] && warning "$message" ;;
        info)    [[ $LOG_LEVEL -ge 3 ]] && info "$message" ;;
        debug)   [[ $LOG_LEVEL -ge 4 ]] && debug "$message" ;;
    esac
}

# 絶対パスの取得
get_absolute_path() {
    local path="$1"
    if [[ -d "$path" ]]; then
        cd "$path" && pwd
    else
        echo "$path"
    fi
}

# ディレクトリの存在確認
check_directory() {
    local dir="$1"
    if [[ ! -d "$dir" ]]; then
        error "Directory does not exist: $dir"
        return 1
    fi
    return 0
}

# ファイルの存在確認
check_file() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        error "File does not exist: $file"
        return 1
    fi
    return 0
}

# 実行可能ファイルの確認
check_executable() {
    local cmd="$1"
    if ! command -v "$cmd" >/dev/null 2>&1; then
        error "Command not found: $cmd"
        return 1
    fi
    return 0
}

# 一時ディレクトリの作成
create_temp_dir() {
    local prefix="${1:-wata}"
    mktemp -d -t "${prefix}.XXXXXX"
}

# 一時ファイルの作成
create_temp_file() {
    local prefix="${1:-wata}"
    mktemp -t "${prefix}.XXXXXX"
}

# クリーンアップ処理
cleanup() {
    local temp_dir="${TEMP_DIR:-}"
    if [[ -n "$temp_dir" && -d "$temp_dir" ]]; then
        rm -rf "$temp_dir"
    fi
}

# 終了時のクリーンアップ設定
setup_cleanup() {
    trap cleanup EXIT
}

# 文字列のトリム
trim() {
    local str="$1"
    # 先頭と末尾の空白を削除
    str="${str#"${str%%[![:space:]]*}"}"
    str="${str%"${str##*[![:space:]]}"}"
    echo "$str"
}

# 文字列の検証（空でない）
validate_non_empty() {
    local str="$1"
    local name="${2:-string}"
    
    if [[ -z "$str" ]]; then
        error "$name cannot be empty"
        return 1
    fi
    return 0
}

# 数値の検証
validate_number() {
    local num="$1"
    local name="${2:-number}"
    
    if ! [[ "$num" =~ ^[0-9]+$ ]]; then
        error "$name must be a number: $num"
        return 1
    fi
    return 0
}

# パスの正規化
normalize_path() {
    local path="$1"
    # 相対パスを絶対パスに変換
    if [[ "$path" != /* ]]; then
        path="$(pwd)/$path"
    fi
    # 冗長なパス要素を削除
    path="$(cd "$(dirname "$path")" && pwd)/$(basename "$path")"
    echo "$path"
}

# セーフなファイル名の生成
safe_filename() {
    local name="$1"
    # 危険な文字を置換
    name="${name//[^a-zA-Z0-9._-]/_}"
    # 先頭のドットを削除
    name="${name#.}"
    echo "$name"
}

# プロセスの存在確認
is_process_running() {
    local pid="$1"
    kill -0 "$pid" 2>/dev/null
}

# プロセスの終了待機
wait_for_process() {
    local pid="$1"
    local timeout="${2:-10}"
    local count=0
    
    while is_process_running "$pid" && [[ $count -lt $timeout ]]; do
        sleep 1
        ((count++))
    done
    
    if is_process_running "$pid"; then
        return 1
    fi
    return 0
}
