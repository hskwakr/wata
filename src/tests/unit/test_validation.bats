#!/usr/bin/env bats
# Test file: test_validation.bats
# Description: Unit tests for validation functions

load 'bats-assert/load'
load 'bats-support/load'

# テスト用の一時ディレクトリ
setup() {
    TEST_DIR=$(mktemp -d)
    cd "$TEST_DIR"
    
    # ライブラリの読み込み
    source "$(dirname "$BATS_TEST_DIRNAME")/../lib/validation.sh"
}

teardown() {
    cd /
    rm -rf "$TEST_DIR"
}

# タスク名の検証テスト
@test "validate_task_name succeeds with valid task name" {
    run validate_task_name "test-task"
    assert_success
}

# タスク名の検証テスト（無効な文字）
@test "validate_task_name fails with invalid characters" {
    run validate_task_name "test_task"
    assert_failure
    assert_output --partial "must contain only lowercase letters"
}

# タスク名の検証テスト（空文字列）
@test "validate_task_name fails with empty string" {
    run validate_task_name ""
    assert_failure
    assert_output --partial "cannot be empty"
}

# タスク名の検証テスト（長すぎる）
@test "validate_task_name fails with too long name" {
    local long_name=$(printf "a%.0s" {1..65})
    run validate_task_name "$long_name"
    assert_failure
    assert_output --partial "too long"
}

# タスク名の検証テスト（ハイフンで始まる）
@test "validate_task_name fails with hyphen at start" {
    run validate_task_name "-test"
    assert_failure
    assert_output --partial "cannot start with hyphen"
}

# タスク名の検証テスト（ハイフンで終わる）
@test "validate_task_name fails with hyphen at end" {
    run validate_task_name "test-"
    assert_failure
    assert_output --partial "cannot end with hyphen"
}

# タスク名の検証テスト（連続するハイフン）
@test "validate_task_name fails with consecutive hyphens" {
    run validate_task_name "test--name"
    assert_failure
    assert_output --partial "cannot contain consecutive hyphens"
}

# リポジトリ名の検証テスト
@test "validate_repo_name succeeds with valid repo name" {
    run validate_repo_name "test-repo"
    assert_success
}

# リポジトリ名の検証テスト（無効な文字）
@test "validate_repo_name fails with invalid characters" {
    run validate_repo_name "test@repo"
    assert_failure
    assert_output --partial "contains invalid characters"
}

# リポジトリ名の検証テスト（空文字列）
@test "validate_repo_name fails with empty string" {
    run validate_repo_name ""
    assert_failure
    assert_output --partial "cannot be empty"
}

# パスの検証テスト
@test "validate_path succeeds with absolute path" {
    run validate_path "/test/path" "test path"
    assert_success
}

# パスの検証テスト（相対パス）
@test "validate_path fails with relative path" {
    run validate_path "test/path" "test path"
    assert_failure
    assert_output --partial "must be an absolute path"
}

# パスの検証テスト（空文字列）
@test "validate_path fails with empty string" {
    run validate_path "" "test path"
    assert_failure
    assert_output --partial "cannot be empty"
}

# ブランチ名の検証テスト
@test "validate_branch_name succeeds with valid branch name" {
    run validate_branch_name "test-branch"
    assert_success
}

# ブランチ名の検証テスト（ドットで始まる）
@test "validate_branch_name fails with dot at start" {
    run validate_branch_name ".test"
    assert_failure
    assert_output --partial "cannot start with dot"
}

# ブランチ名の検証テスト（連続するドット）
@test "validate_branch_name fails with consecutive dots" {
    run validate_branch_name "test..branch"
    assert_failure
    assert_output --partial "cannot contain consecutive dots"
}

# ブランチ名の検証テスト（スラッシュドット）
@test "validate_branch_name fails with slash dot" {
    run validate_branch_name "test/.branch"
    assert_failure
    assert_output --partial "cannot contain '/.'"
}

# ブランチ名の検証テスト（ドットで終わる）
@test "validate_branch_name fails with dot at end" {
    run validate_branch_name "test."
    assert_failure
    assert_output --partial "cannot end with dot"
}

# ブランチ名の検証テスト（アットマーク中括弧）
@test "validate_branch_name fails with at brace" {
    run validate_branch_name "test@{"
    assert_failure
    assert_output --partial "cannot contain '@{'"
}

# ブランチ名の検証テスト（空白文字）
@test "validate_branch_name fails with spaces" {
    run validate_branch_name "test branch"
    assert_failure
    assert_output --partial "cannot contain spaces"
}

# tmuxセッション名の検証テスト
@test "validate_session_name succeeds with valid session name" {
    run validate_session_name "test-session"
    assert_success
}

# tmuxセッション名の検証テスト（非英数字で始まる）
@test "validate_session_name fails with non-alphanumeric start" {
    run validate_session_name "-test"
    assert_failure
    assert_output --partial "must start with alphanumeric character"
}

# tmuxセッション名の検証テスト（無効な文字）
@test "validate_session_name fails with invalid characters" {
    run validate_session_name "test@session"
    assert_failure
    assert_output --partial "contains invalid characters"
}

# tmuxセッション名の検証テスト（空文字列）
@test "validate_session_name fails with empty string" {
    run validate_session_name ""
    assert_failure
    assert_output --partial "cannot be empty"
}

# 数値の検証テスト
@test "validate_number succeeds with valid number" {
    run validate_number "123" 0 1000 "test number"
    assert_success
}

# 数値の検証テスト（範囲外）
@test "validate_number fails with out of range number" {
    run validate_number "1500" 0 1000 "test number"
    assert_failure
    assert_output --partial "must be at most 1000"
}

# 数値の検証テスト（負の数）
@test "validate_number fails with negative number" {
    run validate_number "-1" 0 1000 "test number"
    assert_failure
    assert_output --partial "must be at least 0"
}

# 数値の検証テスト（無効な数値）
@test "validate_number fails with invalid number" {
    run validate_number "abc" 0 1000 "test number"
    assert_failure
    assert_output --partial "must be a positive integer"
}

# ブール値の検証テスト
@test "validate_boolean succeeds with valid boolean" {
    run validate_boolean "true" "test boolean"
    assert_success
    
    run validate_boolean "false" "test boolean"
    assert_success
    
    run validate_boolean "1" "test boolean"
    assert_success
    
    run validate_boolean "0" "test boolean"
    assert_success
}

# ブール値の検証テスト（無効な値）
@test "validate_boolean fails with invalid boolean" {
    run validate_boolean "invalid" "test boolean"
    assert_failure
    assert_output --partial "must be a boolean value"
}

# オプション値の検証テスト
@test "validate_option succeeds with valid option" {
    run validate_option "value1" "value1,value2,value3" "test option"
    assert_success
}

# オプション値の検証テスト（無効な値）
@test "validate_option fails with invalid option" {
    run validate_option "invalid" "value1,value2,value3" "test option"
    assert_failure
    assert_output --partial "must be one of"
}

# ファイル拡張子の検証テスト
@test "validate_file_extension succeeds with valid extension" {
    run validate_file_extension "test.txt" "txt,md,sh" "test file"
    assert_success
}

# ファイル拡張子の検証テスト（無効な拡張子）
@test "validate_file_extension fails with invalid extension" {
    run validate_file_extension "test.doc" "txt,md,sh" "test file"
    assert_failure
    assert_output --partial "must have one of these extensions"
}

# 複合検証テスト
@test "validate_task_repo_combo succeeds with valid combination" {
    run validate_task_repo_combo "test-task" "test-repo"
    assert_success
}

# 複合検証テスト（無効なタスク名）
@test "validate_task_repo_combo fails with invalid task name" {
    run validate_task_repo_combo "test_task" "test-repo"
    assert_failure
}

# 複合検証テスト（無効なリポジトリ名）
@test "validate_task_repo_combo fails with invalid repo name" {
    run validate_task_repo_combo "test-task" "test@repo"
    assert_failure
}

# 検証結果の表示テスト
@test "show_validation_errors displays errors" {
    local errors=("Error 1" "Error 2" "Error 3")
    run show_validation_errors "${errors[@]}"
    assert_failure
    assert_output --partial "Validation failed"
    assert_output --partial "Error 1"
    assert_output --partial "Error 2"
    assert_output --partial "Error 3"
}

# 検証結果の表示テスト（エラーなし）
@test "show_validation_errors succeeds with no errors" {
    run show_validation_errors
    assert_success
}
