#!/usr/bin/env bats
# Test file: test_utils.bats
# Description: Unit tests for utility functions

load 'bats-assert/load'
load 'bats-support/load'

# テスト用の一時ディレクトリ
setup() {
    TEST_DIR=$(mktemp -d)
    cd "$TEST_DIR"
    
    # ライブラリの読み込み
    source "$(dirname "$BATS_TEST_DIRNAME")/../lib/utils.sh"
}

teardown() {
    cd /
    rm -rf "$TEST_DIR"
}

# エラーメッセージのテスト
@test "error function displays error message" {
    run error "Test error message"
    assert_failure
    assert_output --partial "Error: Test error message"
}

# 警告メッセージのテスト
@test "warning function displays warning message" {
    run warning "Test warning message"
    assert_success
    assert_output --partial "Warning: Test warning message"
}

# 情報メッセージのテスト
@test "info function displays info message" {
    run info "Test info message"
    assert_success
    assert_output --partial "Info: Test info message"
}

# デバッグメッセージのテスト
@test "debug function displays debug message when verbose" {
    VERBOSE=true
    run debug "Test debug message"
    assert_success
    assert_output --partial "Debug: Test debug message"
}

# デバッグメッセージのテスト（非詳細モード）
@test "debug function does not display message when not verbose" {
    VERBOSE=false
    run debug "Test debug message"
    assert_success
    assert_output ""
}

# ログレベルの設定テスト
@test "set_log_level sets log level correctly" {
    set_log_level error
    [[ $LOG_LEVEL -eq 1 ]]
    
    set_log_level warning
    [[ $LOG_LEVEL -eq 2 ]]
    
    set_log_level info
    [[ $LOG_LEVEL -eq 3 ]]
    
    set_log_level debug
    [[ $LOG_LEVEL -eq 4 ]]
}

# ログ出力のテスト
@test "log function outputs messages based on level" {
    set_log_level info
    
    run log error "Error message"
    assert_success
    assert_output --partial "Error: Error message"
    
    run log warning "Warning message"
    assert_success
    assert_output --partial "Warning: Warning message"
    
    run log info "Info message"
    assert_success
    assert_output --partial "Info: Info message"
    
    run log debug "Debug message"
    assert_success
    assert_output --partial "Debug: Debug message"
}

# 絶対パスの取得テスト
@test "get_absolute_path returns absolute path" {
    local result
    result=$(get_absolute_path "$TEST_DIR")
    assert_success
    [[ "$result" == "$TEST_DIR" ]]
}

# ディレクトリの存在確認テスト
@test "check_directory succeeds with existing directory" {
    run check_directory "$TEST_DIR"
    assert_success
}

# ディレクトリの存在確認テスト（存在しない場合）
@test "check_directory fails with non-existent directory" {
    run check_directory "/non/existent/directory"
    assert_failure
    assert_output --partial "Directory does not exist"
}

# ファイルの存在確認テスト
@test "check_file succeeds with existing file" {
    echo "test content" > test_file.txt
    run check_file "test_file.txt"
    assert_success
}

# ファイルの存在確認テスト（存在しない場合）
@test "check_file fails with non-existent file" {
    run check_file "non_existent_file.txt"
    assert_failure
    assert_output --partial "File does not exist"
}

# 実行可能ファイルの確認テスト
@test "check_executable succeeds with existing command" {
    run check_executable "ls"
    assert_success
}

# 実行可能ファイルの確認テスト（存在しない場合）
@test "check_executable fails with non-existent command" {
    run check_executable "non_existent_command"
    assert_failure
    assert_output --partial "Command not found"
}

# 一時ディレクトリの作成テスト
@test "create_temp_dir creates temporary directory" {
    local temp_dir
    temp_dir=$(create_temp_dir "test")
    assert_success
    [[ -d "$temp_dir" ]]
    rm -rf "$temp_dir"
}

# 一時ファイルの作成テスト
@test "create_temp_file creates temporary file" {
    local temp_file
    temp_file=$(create_temp_file "test")
    assert_success
    [[ -f "$temp_file" ]]
    rm -f "$temp_file"
}

# 文字列のトリムテスト
@test "trim function trims whitespace" {
    local result
    result=$(trim "  test string  ")
    assert_success
    [[ "$result" == "test string" ]]
}

# 文字列の検証テスト
@test "validate_non_empty succeeds with non-empty string" {
    run validate_non_empty "test" "test string"
    assert_success
}

# 文字列の検証テスト（空文字列）
@test "validate_non_empty fails with empty string" {
    run validate_non_empty "" "test string"
    assert_failure
    assert_output --partial "cannot be empty"
}

# 数値の検証テスト
@test "validate_number succeeds with valid number" {
    run validate_number "123" "test number"
    assert_success
}

# 数値の検証テスト（無効な数値）
@test "validate_number fails with invalid number" {
    run validate_number "abc" "test number"
    assert_failure
    assert_output --partial "must be a number"
}

# パスの正規化テスト
@test "normalize_path normalizes relative path" {
    local result
    result=$(normalize_path "test")
    assert_success
    [[ "$result" == "$TEST_DIR/test" ]]
}

# セーフなファイル名の生成テスト
@test "safe_filename generates safe filename" {
    local result
    result=$(safe_filename "test@file#name")
    assert_success
    [[ "$result" == "test_file_name" ]]
}

# プロセスの存在確認テスト
@test "is_process_running succeeds with existing process" {
    sleep 1 &
    local pid=$!
    run is_process_running "$pid"
    assert_success
    kill "$pid" 2>/dev/null || true
}

# プロセスの存在確認テスト（存在しないプロセス）
@test "is_process_running fails with non-existent process" {
    run is_process_running 99999
    assert_failure
}

# プロセスの終了待機テスト
@test "wait_for_process waits for process to finish" {
    sleep 1 &
    local pid=$!
    run wait_for_process "$pid" 5
    assert_success
}
