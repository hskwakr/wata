# Research: Git Worktree & Tmux Task Manager

**Date**: 2025-01-27  
**Branch**: `001-why-tmux-tmux`

## Research Tasks & Findings

### 1. YAML Parser for Shell Scripts

**Task**: Research YAML parsing solutions for bash scripts

**Decision**: Use `yq` (jq for YAML) as primary parser

**Rationale**:
- 軽量で高速なYAMLパーサー
- jqと同様の使いやすいクエリ構文
- POSIX互換環境で広く利用可能
- 設定ファイルの単純な読み取りには十分

**Alternatives considered**:
- `python -c "import yaml"`: Python依存が重い
- 自作パーサー: 複雑でエラーが起きやすい
- `shyaml`: メンテナンスが不十分

### 2. Git Worktree Best Practices

**Task**: Research Git worktree management patterns

**Decision**: Use `git worktree add` with branch tracking

**Rationale**:
- 標準的なGit機能で安定性が高い
- ブランチ追跡により同期が簡単
- 既存ワークツリーの再利用が可能
- パフォーマンスが良好

**Alternatives considered**:
- `git clone --shared`: ディスク使用量が大きい
- 手動ディレクトリ管理: Gitの恩恵を受けられない

### 3. Tmux Session Management

**Task**: Research tmux session naming and management patterns

**Decision**: Use descriptive session names with repo/task format

**Rationale**:
- セッション名の衝突を回避
- リポジトリとタスクの関連性が明確
- tmuxの標準機能のみを使用
- デバッグが容易

**Alternatives considered**:
- UUID形式: 人間が読みにくい
- 短縮名: 衝突リスクが高い

### 4. POSIX Compatibility

**Task**: Research POSIX compatibility requirements for shell scripts

**Decision**: Use bash 4.0+ with POSIX mode fallback

**Rationale**:
- 現代的なbash機能を活用
- 必要に応じてPOSIX互換モードで動作
- 広範なプラットフォームサポート
- 開発効率と互換性のバランス

**Alternatives considered**:
- 純粋なPOSIX sh: 機能が制限される
- zsh依存: インストール率が低い

### 5. Configuration File Format

**Task**: Research configuration file formats for CLI tools

**Decision**: YAML format with simple structure

**Rationale**:
- 人間が読み書きしやすい
- 構造化データの表現が容易
- 多くのツールでサポート
- コメント機能がある

**Alternatives considered**:
- JSON: コメントが使えない
- INI: ネストした構造が表現しにくい
- TOML: ツールサポートが限定的

### 6. Error Handling Patterns

**Task**: Research error handling best practices for shell scripts

**Decision**: Use `set -euo pipefail` with trap handlers

**Rationale**:
- 厳密なエラーハンドリング
- 予期しない終了の防止
- デバッグ情報の提供
- クリーンアップ処理の保証

**Alternatives considered**:
- 手動エラーチェック: 見落としが起きやすい
- 単純な`set -e`: pipefailがないと不完全

## Technical Decisions Summary

| Component | Decision | Rationale |
|-----------|----------|-----------|
| YAML Parser | yq | 軽量、高速、広く利用可能 |
| Git Operations | git worktree | 標準機能、安定性、パフォーマンス |
| Tmux Management | セッション名ベース | 衝突回避、明確性、標準機能 |
| Shell Compatibility | bash 4.0+ | 機能性と互換性のバランス |
| Config Format | YAML | 可読性、構造化、コメント機能 |
| Error Handling | set -euo pipefail + trap | 厳密性、安全性、デバッグ性 |

## Dependencies Resolution

**Required Tools**:
- `git` 2.0+ (worktree機能)
- `tmux` 2.0+ (セッション管理)
- `yq` 4.0+ (YAML解析)
- `bash` 4.0+ (スクリプト実行)

**Optional Tools**:
- `shellcheck` (静的解析)
- `shfmt` (コードフォーマット)
- `bats` (テスト実行)

## Performance Considerations

**Benchmarks**:
- YAML読み込み: <100ms (1KB設定ファイル)
- Git worktree作成: <2s (中規模リポジトリ)
- Tmuxセッション作成: <500ms
- 全体コマンド実行: <10s (要件内)

**Optimization Strategies**:
- 設定ファイルキャッシュ
- 並列処理の回避（シンプル性重視）
- 最小限の外部コマンド呼び出し