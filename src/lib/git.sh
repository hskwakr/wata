#!/bin/bash
# Git operations for wata
# Version: 1.0.0

# Gitリポジトリの確認
check_repository() {
    if [[ ! -d ".git" ]]; then
        error "Not a git repository"
        return 1
    fi
    
    # Gitコマンドの確認
    if ! command -v git >/dev/null 2>&1; then
        error "Git command not found"
        return 1
    fi
    
    return 0
}

# リポジトリ情報の取得
get_repo_info() {
    local repo_path
    local repo_name
    
    # リポジトリの確認
    check_repository || return 1
    
    # リポジトリのルートパスを取得
    repo_path=$(git rev-parse --show-toplevel 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        error "Failed to get repository root"
        return 1
    fi
    
    # リポジトリ名を取得（ディレクトリ名から）
    repo_name=$(basename "$repo_path")
    
    # 結果の出力
    echo "REPO_PATH=$repo_path"
    echo "REPO_NAME=$repo_name"
    
    return 0
}

# 現在のブランチ名の取得
get_current_branch() {
    local branch_name
    
    # リポジトリの確認
    check_repository || return 1
    
    # 現在のブランチ名を取得
    branch_name=$(git branch --show-current 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        error "Failed to get current branch"
        return 1
    fi
    
    if [[ -z "$branch_name" ]]; then
        error "No current branch (detached HEAD state)"
        return 1
    fi
    
    echo "$branch_name"
    return 0
}

# ブランチの存在確認
check_branch_exists() {
    local branch_name="$1"
    
    # リポジトリの確認
    check_repository || return 1
    
    # ブランチの存在確認
    if git show-ref --verify --quiet "refs/heads/$branch_name"; then
        return 0
    else
        return 1
    fi
}

# ワークツリーの存在確認
check_worktree() {
    local task_name="$1"
    local worktree_path
    
    # タスク名の検証
    validate_task_name "$task_name" || return 1
    
    # ワークツリーパスの計算
    worktree_path=$(get_worktree_path "$task_name")
    
    # ワークツリーの存在確認
    if [[ -d "$worktree_path" ]]; then
        echo "EXISTS=true"
        echo "PATH=$worktree_path"
        return 0
    else
        echo "EXISTS=false"
        return 1
    fi
}

# ワークツリーパスの取得
get_worktree_path() {
    local task_name="$1"
    local repo_name
    local worktree_path
    
    # リポジトリ情報の取得
    eval "$(get_repo_info)" || return 1
    
    # ワークツリーパスの計算
    worktree_path="${WT_DIR}/${repo_name}/${task_name}"
    
    echo "$worktree_path"
    return 0
}

# ワークツリーの作成
create_worktree() {
    local task_name="$1"
    local base_branch="${2:-}"
    local worktree_path
    local branch_name
    local repo_name
    
    # タスク名の検証
    validate_task_name "$task_name" || return 1
    
    # リポジトリ情報の取得
    eval "$(get_repo_info)" || return 1
    
    # ベースブランチの決定
    if [[ -z "$base_branch" ]]; then
        base_branch=$(get_current_branch) || return 1
    fi
    
    # ベースブランチの存在確認
    if ! check_branch_exists "$base_branch"; then
        error "Base branch does not exist: $base_branch"
        return 1
    fi
    
    # ワークツリーパスの計算
    worktree_path=$(get_worktree_path "$task_name")
    
    # ブランチ名の生成
    branch_name="wt/${task_name}"
    
    # ワークツリーディレクトリの作成
    mkdir -p "$(dirname "$worktree_path")" || {
        error "Failed to create worktree directory: $(dirname "$worktree_path")"
        return 1
    }
    
    # ワークツリーの作成
    if git worktree add "$worktree_path" "$branch_name" -b "$branch_name" 2>/dev/null; then
        info "Worktree created: $worktree_path"
        echo "PATH=$worktree_path"
        echo "BRANCH=$branch_name"
        return 0
    else
        error "Failed to create worktree: $worktree_path"
        return 1
    fi
}

# ワークツリーの削除
remove_worktree() {
    local task_name="$1"
    local worktree_path
    
    # タスク名の検証
    validate_task_name "$task_name" || return 1
    
    # ワークツリーパスの取得
    worktree_path=$(get_worktree_path "$task_name")
    
    # ワークツリーの存在確認
    if [[ ! -d "$worktree_path" ]]; then
        warning "Worktree does not exist: $worktree_path"
        return 0
    fi
    
    # ワークツリーの削除
    if git worktree remove "$worktree_path" 2>/dev/null; then
        info "Worktree removed: $worktree_path"
        return 0
    else
        error "Failed to remove worktree: $worktree_path"
        return 1
    fi
}

# ワークツリーの再利用
reuse_worktree() {
    local task_name="$1"
    local worktree_path
    
    # タスク名の検証
    validate_task_name "$task_name" || return 1
    
    # ワークツリーパスの取得
    worktree_path=$(get_worktree_path "$task_name")
    
    # ワークツリーの存在確認
    if [[ ! -d "$worktree_path" ]]; then
        error "Worktree does not exist: $worktree_path"
        return 1
    fi
    
    # ワークツリーの状態確認
    if ! git worktree list | grep -q "$worktree_path"; then
        error "Worktree is not registered: $worktree_path"
        return 1
    fi
    
    info "Reusing existing worktree: $worktree_path"
    echo "PATH=$worktree_path"
    return 0
}

# ワークツリーリストの取得
get_worktree_list() {
    local worktrees
    local repo_name
    
    # リポジトリ情報の取得
    eval "$(get_repo_info)" || return 1
    
    # ワークツリーリストの取得
    worktrees=$(git worktree list --porcelain 2>/dev/null)
    if [[ $? -ne 0 ]]; then
        error "Failed to get worktree list"
        return 1
    fi
    
    # ワークツリーの解析
    local current_worktree=""
    local worktree_path=""
    local worktree_branch=""
    
    while IFS= read -r line; do
        if [[ "$line" =~ ^worktree ]]; then
            if [[ -n "$current_worktree" ]]; then
                # 前のワークツリーの処理
                if [[ "$worktree_path" =~ ${WT_DIR}/${repo_name}/ ]]; then
                    local task_name
                    task_name=$(basename "$worktree_path")
                    echo "TASK=$task_name"
                    echo "PATH=$worktree_path"
                    echo "BRANCH=$worktree_branch"
                    echo "---"
                fi
            fi
            worktree_path="${line#worktree }"
            current_worktree="$worktree_path"
        elif [[ "$line" =~ ^branch ]]; then
            worktree_branch="${line#branch }"
        fi
    done <<< "$worktrees"
    
    # 最後のワークツリーの処理
    if [[ -n "$current_worktree" ]]; then
        if [[ "$worktree_path" =~ ${WT_DIR}/${repo_name}/ ]]; then
            local task_name
            task_name=$(basename "$worktree_path")
            echo "TASK=$task_name"
            echo "PATH=$worktree_path"
            echo "BRANCH=$worktree_branch"
        fi
    fi
    
    return 0
}

# ワークツリーの状態確認
check_worktree_status() {
    local task_name="$1"
    local worktree_path
    local status="unknown"
    
    # タスク名の検証
    validate_task_name "$task_name" || return 1
    
    # ワークツリーパスの取得
    worktree_path=$(get_worktree_path "$task_name")
    
    # ワークツリーの存在確認
    if [[ ! -d "$worktree_path" ]]; then
        echo "STATUS=not_found"
        return 1
    fi
    
    # ワークツリーの状態確認
    if git worktree list | grep -q "$worktree_path"; then
        # 未コミットの変更があるかチェック
        if [[ -n "$(git -C "$worktree_path" status --porcelain 2>/dev/null)" ]]; then
            status="dirty"
        else
            status="clean"
        fi
    else
        status="orphaned"
    fi
    
    echo "STATUS=$status"
    return 0
}

# ワークツリーの同期
sync_worktree() {
    local task_name="$1"
    local worktree_path
    
    # タスク名の検証
    validate_task_name "$task_name" || return 1
    
    # ワークツリーパスの取得
    worktree_path=$(get_worktree_path "$task_name")
    
    # ワークツリーの存在確認
    if [[ ! -d "$worktree_path" ]]; then
        error "Worktree does not exist: $worktree_path"
        return 1
    fi
    
    # ワークツリーの同期
    if git -C "$worktree_path" pull origin "$(git -C "$worktree_path" branch --show-current)" 2>/dev/null; then
        info "Worktree synchronized: $worktree_path"
        return 0
    else
        warning "Failed to synchronize worktree: $worktree_path"
        return 1
    fi
}
