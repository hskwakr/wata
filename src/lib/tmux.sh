#!/bin/bash
# Tmux operations for wata
# Version: 1.0.0

# tmuxコマンドの確認
check_tmux() {
    if ! command -v tmux >/dev/null 2>&1; then
        error "tmux command not found"
        return 1
    fi
    
    return 0
}

# セッション名の生成
generate_session_name() {
    local repo_name="$1"
    local task_name="$2"
    local session_name
    
    # 引数の検証
    validate_repo_name "$repo_name" || return 1
    validate_task_name "$task_name" || return 1
    
    # セッション名の生成
    session_name="${repo_name}/${task_name}"
    
    # セッション名の検証
    validate_session_name "$session_name" || return 1
    
    echo "$session_name"
    return 0
}

# セッションの存在確認
check_session() {
    local repo_name="$1"
    local task_name="$2"
    local session_name
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # セッション名の生成
    session_name=$(generate_session_name "$repo_name" "$task_name") || return 1
    
    # セッションの存在確認
    if tmux has-session -t "$session_name" 2>/dev/null; then
        echo "EXISTS=true"
        echo "NAME=$session_name"
        return 0
    else
        echo "EXISTS=false"
        return 1
    fi
}

# セッションの作成
create_session() {
    local repo_name="$1"
    local task_name="$2"
    local worktree_path="$3"
    local session_name
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # 引数の検証
    validate_repo_name "$repo_name" || return 1
    validate_task_name "$task_name" || return 1
    validate_path "$worktree_path" "worktree path" || return 1
    
    # セッション名の生成
    session_name=$(generate_session_name "$repo_name" "$task_name") || return 1
    
    # セッションの存在確認
    if tmux has-session -t "$session_name" 2>/dev/null; then
        error "Session already exists: $session_name"
        return 1
    fi
    
    # セッションの作成
    if tmux new-session -d -s "$session_name" -c "$worktree_path" 2>/dev/null; then
        info "Session created: $session_name"
        echo "NAME=$session_name"
        echo "STATUS=running"
        return 0
    else
        error "Failed to create session: $session_name"
        return 1
    fi
}

# セッションへの接続
attach_session() {
    local repo_name="$1"
    local task_name="$2"
    local session_name
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # セッション名の生成
    session_name=$(generate_session_name "$repo_name" "$task_name") || return 1
    
    # セッションの存在確認
    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        error "Session does not exist: $session_name"
        return 1
    fi
    
    # セッションへの接続
    if tmux attach-session -t "$session_name" 2>/dev/null; then
        info "Attached to session: $session_name"
        return 0
    else
        error "Failed to attach to session: $session_name"
        return 1
    fi
}

# セッションの終了
stop_session() {
    local repo_name="$1"
    local task_name="$2"
    local session_name
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # セッション名の生成
    session_name=$(generate_session_name "$repo_name" "$task_name") || return 1
    
    # セッションの存在確認
    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        warning "Session does not exist: $session_name"
        return 0
    fi
    
    # セッションの終了
    if tmux kill-session -t "$session_name" 2>/dev/null; then
        info "Session stopped: $session_name"
        return 0
    else
        error "Failed to stop session: $session_name"
        return 1
    fi
}

# セッションリストの取得
list_sessions() {
    local sessions
    local repo_name="${1:-}"
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # セッションリストの取得
    sessions=$(tmux list-sessions -F "#{session_name}:#{session_created}:#{session_attached}" 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        error "Failed to get session list"
        return 1
    fi
    
    # セッションの解析
    while IFS= read -r line; do
        if [[ -z "$line" ]]; then
            continue
        fi
        
        local session_name
        local created_time
        local attached_status
        
        IFS=':' read -r session_name created_time attached_status <<< "$line"
        
        # リポジトリ名のフィルタリング
        if [[ -n "$repo_name" ]]; then
            if [[ "$session_name" =~ ^${repo_name}/ ]]; then
                echo "SESSION=$session_name"
                echo "CREATED=$created_time"
                echo "ATTACHED=$attached_status"
                echo "---"
            fi
        else
            echo "SESSION=$session_name"
            echo "CREATED=$created_time"
            echo "ATTACHED=$attached_status"
            echo "---"
        fi
    done <<< "$sessions"
    
    return 0
}

# セッションの状態確認
get_session_status() {
    local repo_name="$1"
    local task_name="$2"
    local session_name
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # セッション名の生成
    session_name=$(generate_session_name "$repo_name" "$task_name") || return 1
    
    # セッションの存在確認
    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        echo "STATUS=not_found"
        return 1
    fi
    
    # セッションの状態確認
    local attached
    attached=$(tmux list-sessions -F "#{session_attached}" -t "$session_name" 2>/dev/null)
    
    if [[ "$attached" == "1" ]]; then
        echo "STATUS=attached"
    else
        echo "STATUS=detached"
    fi
    
    return 0
}

# セッションの再起動
restart_session() {
    local repo_name="$1"
    local task_name="$2"
    local worktree_path="$3"
    local session_name
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # 引数の検証
    validate_repo_name "$repo_name" || return 1
    validate_task_name "$task_name" || return 1
    validate_path "$worktree_path" "worktree path" || return 1
    
    # セッション名の生成
    session_name=$(generate_session_name "$repo_name" "$task_name") || return 1
    
    # 既存セッションの終了
    if tmux has-session -t "$session_name" 2>/dev/null; then
        tmux kill-session -t "$session_name" 2>/dev/null || {
            warning "Failed to stop existing session: $session_name"
        }
    fi
    
    # セッションの作成
    if tmux new-session -d -s "$session_name" -c "$worktree_path" 2>/dev/null; then
        info "Session restarted: $session_name"
        echo "NAME=$session_name"
        echo "STATUS=running"
        return 0
    else
        error "Failed to restart session: $session_name"
        return 1
    fi
}

# セッションの情報取得
get_session_info() {
    local repo_name="$1"
    local task_name="$2"
    local session_name
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    # セッション名の生成
    session_name=$(generate_session_name "$repo_name" "$task_name") || return 1
    
    # セッションの存在確認
    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        error "Session does not exist: $session_name"
        return 1
    fi
    
    # セッション情報の取得
    local created_time
    local attached_status
    local window_count
    
    created_time=$(tmux list-sessions -F "#{session_created}" -t "$session_name" 2>/dev/null)
    attached_status=$(tmux list-sessions -F "#{session_attached}" -t "$session_name" 2>/dev/null)
    window_count=$(tmux list-windows -t "$session_name" 2>/dev/null | wc -l)
    
    echo "NAME=$session_name"
    echo "CREATED=$created_time"
    echo "ATTACHED=$attached_status"
    echo "WINDOWS=$window_count"
    
    return 0
}

# セッションのクリーンアップ
cleanup_sessions() {
    local repo_name="${1:-}"
    local force="${2:-false}"
    
    # tmuxコマンドの確認
    check_tmux || return 1
    
    local sessions
    sessions=$(tmux list-sessions -F "#{session_name}" 2>/dev/null)
    
    if [[ -z "$sessions" ]]; then
        info "No sessions to cleanup"
        return 0
    fi
    
    # セッションのクリーンアップ
    while IFS= read -r session_name; do
        if [[ -z "$session_name" ]]; then
            continue
        fi
        
        # リポジトリ名のフィルタリング
        if [[ -n "$repo_name" ]]; then
            if [[ ! "$session_name" =~ ^${repo_name}/ ]]; then
                continue
            fi
        fi
        
        # セッションの終了
        if tmux kill-session -t "$session_name" 2>/dev/null; then
            info "Session cleaned up: $session_name"
        else
            warning "Failed to cleanup session: $session_name"
        fi
    done <<< "$sessions"
    
    return 0
}
