#!/usr/bin/env bats
# Test file: test_cli_attach.bats
# Description: Contract tests for CLI attach command

load 'bats-assert/load'
load 'bats-support/load'

# テスト用の一時ディレクトリ
setup() {
    TEST_DIR=$(mktemp -d)
    cd "$TEST_DIR"
    
    # Gitリポジトリの初期化
    git init
    git config user.name "Test User"
    git config user.email "test@example.com"
    echo "initial content" > README.md
    git add README.md
    git commit -m "Initial commit"
    
    # wataスクリプトのパス
    WATA_SCRIPT="$(dirname "$BATS_TEST_DIRNAME")/../bin/wata"
}

teardown() {
    cd /
    rm -rf "$TEST_DIR"
}

# 正常なタスク名での接続
@test "attach command with valid task name" {
    run "$WATA_SCRIPT" attach test-task
    
    # この時点では実装されていないため、エラーが期待される
    assert_failure
    assert_output --partial "Not implemented yet"
}

# 無効なタスク名での接続
@test "attach command with invalid task name" {
    run "$WATA_SCRIPT" attach "Invalid_Task"
    
    assert_failure
    # 実装後は適切なエラーメッセージが期待される
}

# 空のタスク名での接続
@test "attach command with empty task name" {
    run "$WATA_SCRIPT" attach ""
    
    assert_failure
}

# 存在しないタスクでの接続
@test "attach command with non-existent task" {
    run "$WATA_SCRIPT" attach non-existent-task
    
    assert_failure
    # 実装後は適切なエラーメッセージが期待される
}

# 長すぎるタスク名での接続
@test "attach command with too long task name" {
    long_name=$(printf "a%.0s" {1..65})
    run "$WATA_SCRIPT" attach "$long_name"
    
    assert_failure
}

# ハイフンで始まるタスク名での接続
@test "attach command with task name starting with hyphen" {
    run "$WATA_SCRIPT" attach "-invalid"
    
    assert_failure
}

# ハイフンで終わるタスク名での接続
@test "attach command with task name ending with hyphen" {
    run "$WATA_SCRIPT" attach "invalid-"
    
    assert_failure
}

# 連続するハイフンを含むタスク名での接続
@test "attach command with consecutive hyphens" {
    run "$WATA_SCRIPT" attach "invalid--name"
    
    assert_failure
}

# 大文字を含むタスク名での接続
@test "attach command with uppercase letters" {
    run "$WATA_SCRIPT" attach "InvalidName"
    
    assert_failure
}

# 有効なタスク名のパターン
@test "attach command with various valid task names" {
    local valid_names=(
        "task"
        "test-task"
        "task123"
        "123-task"
        "a"
        "a-b"
        "a1-b2"
    )
    
    for name in "${valid_names[@]}"; do
        run "$WATA_SCRIPT" attach "$name"
        # 実装後は成功するべき（タスクが存在する場合）
        assert_failure  # 現在は実装されていないため
    done
}

# ヘルプオプション
@test "attach command with help option" {
    run "$WATA_SCRIPT" attach --help
    
    assert_success
    assert_output --partial "usage"
}

# 無効なオプション
@test "attach command with invalid option" {
    run "$WATA_SCRIPT" attach test-task --invalid-option
    
    assert_failure
}

# 引数が不足している場合
@test "attach command without task name" {
    run "$WATA_SCRIPT" attach
    
    assert_failure
}

# 余分な引数がある場合
@test "attach command with extra arguments" {
    run "$WATA_SCRIPT" attach test-task extra-arg
    
    assert_failure
}

# 複数のタスク名が指定された場合
@test "attach command with multiple task names" {
    run "$WATA_SCRIPT" attach task1 task2
    
    assert_failure
}

# 空白文字を含むタスク名
@test "attach command with task name containing spaces" {
    run "$WATA_SCRIPT" attach "task name"
    
    assert_failure
}

# 特殊文字を含むタスク名
@test "attach command with task name containing special characters" {
    run "$WATA_SCRIPT" attach "task@name"
    
    assert_failure
}

# 数字のみのタスク名
@test "attach command with numeric-only task name" {
    run "$WATA_SCRIPT" attach "123"
    
    # 実装後は有効なタスク名として扱われるべき
    assert_failure  # 現在は実装されていないため
}

# ハイフンのみのタスク名
@test "attach command with hyphen-only task name" {
    run "$WATA_SCRIPT" attach "-"
    
    assert_failure
}

# 空文字列のタスク名
@test "attach command with empty string task name" {
    run "$WATA_SCRIPT" attach ""
    
    assert_failure
}

# 非常に長いタスク名
@test "attach command with very long task name" {
    very_long_name=$(printf "a%.0s" {1..1000})
    run "$WATA_SCRIPT" attach "$very_long_name"
    
    assert_failure
}
