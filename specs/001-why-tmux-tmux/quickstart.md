# Quick Start Guide: wata

**Version**: 1.0.0  
**Date**: 2025-01-27

## Prerequisites

### Required Tools
- **Git**: 2.0+ (worktree機能が必要)
- **tmux**: 2.0+ (セッション管理機能が必要)
- **yq**: 4.0+ (YAML解析用)

### Installation Check
```bash
# 必要なツールの確認
git --version
tmux -V
yq --version
```

## Installation

### Option 1: Direct Download
```bash
# リポジトリから直接ダウンロード
curl -L https://github.com/your-org/wata/releases/latest/download/wata -o /usr/local/bin/wata
chmod +x /usr/local/bin/wata
```

### Option 2: From Source
```bash
# ソースからビルド
git clone https://github.com/your-org/wata.git
cd wata
make install
```

## Configuration (Optional)

### Create Configuration File
```bash
# デフォルト設定ファイルを作成
wata config init

# カスタム設定ファイルを作成
cat > ~/.wt.config.yaml << EOF
wt_dir: /data/development/worktrees
EOF
```

### Verify Configuration
```bash
# 現在の設定を確認
wata config show
```

## Basic Usage

### 1. Start a New Task
```bash
# Gitリポジトリ内で新しいタスクを開始
cd /path/to/your/repo
wata start feature-auth

# 特定のブランチから作成
wata start feature-auth --base main

# 既存のワークツリーを再利用
wata start feature-auth --reuse
```

**Expected Output**:
```
Creating worktree for feature-auth...
Branch: wt/feature-auth
Worktree: /home/user/.wt/your-repo/feature-auth
Tmux session: your-repo/feature-auth
Attaching to session...
```

### 2. Attach to Existing Task
```bash
# 既存のタスクセッションに接続
wata attach feature-auth
```

### 3. List Active Tasks
```bash
# すべてのタスクを表示
wata list

# アクティブなタスクのみ表示
wata list --active

# JSON形式で出力
wata list --json
```

**Expected Output**:
```
Active Tasks:
  feature-auth    your-repo/feature-auth    /home/user/.wt/your-repo/feature-auth
  bug-fix-123     your-repo/bug-fix-123     /home/user/.wt/your-repo/bug-fix-123

Stopped Tasks:
  old-feature     your-repo/old-feature     /home/user/.wt/your-repo/old-feature
```

### 4. Stop a Task
```bash
# tmuxセッションを終了（ワークツリーは保持）
wata stop feature-auth
```

## Advanced Usage

### Handle Existing Worktrees
```bash
# 既存ワークツリーがある場合の対話
wata start feature-auth
# → "Worktree already exists. Reuse (r) or recreate (c)? [r/c]: "

# 強制的に再作成
wata start feature-auth --recreate

# 強制的に再利用
wata start feature-auth --reuse
```

### Custom Base Directory
```bash
# 設定ファイルでカスタムディレクトリを指定
cat > ~/.wt.config.yaml << EOF
wt_dir: /data/development/worktrees
EOF

wata start feature-auth
# → Worktree: /data/development/worktrees/your-repo/feature-auth
```

## Common Workflows

### Feature Development
```bash
# 1. 新しいフィーチャーを開始
wata start feature-user-management

# 2. 開発作業
# (tmuxセッション内で作業)

# 3. 一時的に停止
# Ctrl+b, d でデタッチ

# 4. 再開
wata attach feature-user-management

# 5. 完了時
wata stop feature-user-management
```

### Bug Fix
```bash
# 1. バグ修正用タスクを作成
wata start bug-fix-123 --base main

# 2. 修正作業
# (tmuxセッション内で作業)

# 3. テストとコミット
# (tmuxセッション内で作業)

# 4. 完了
wata stop bug-fix-123
```

### Multiple Features
```bash
# 複数のフィーチャーを並行開発
wata start feature-auth
wata start feature-payment
wata start feature-ui

# 各フィーチャー間を切り替え
wata attach feature-auth
wata attach feature-payment
wata attach feature-ui
```

## Troubleshooting

### Common Issues

#### 1. "Not a git repository" Error
```bash
# 現在のディレクトリがGitリポジトリでない
cd /path/to/git/repo
wata start feature-auth
```

#### 2. "tmux session already exists" Error
```bash
# 既存のセッションを確認
tmux list-sessions

# 手動でセッションを終了
tmux kill-session -t your-repo/feature-auth

# 再度開始
wata start feature-auth
```

#### 3. "Permission denied" Error
```bash
# ワークツリーディレクトリの権限確認
ls -la ~/.wt/

# 権限を修正
chmod 755 ~/.wt/
```

#### 4. Configuration File Issues
```bash
# 設定ファイルの構文確認
yq eval ~/.wt.config.yaml

# デフォルト設定でリセット
rm ~/.wt.config.yaml
wata config init
```

### Debug Mode
```bash
# 詳細なログを有効にして実行
wata --verbose start feature-auth
```

### Clean Up
```bash
# 停止したタスクのワークツリーを手動削除
rm -rf ~/.wt/your-repo/old-feature
```

## Best Practices

### 1. Naming Conventions
- タスク名は小文字英数字とハイフンのみ使用
- 意味のある名前を付ける（例: `feature-auth`, `bug-fix-123`）
- 長すぎる名前は避ける（64文字以下）

### 2. Workflow Organization
- 1つのタスクにつき1つのフィーチャー/バグ修正
- 完了したタスクは定期的にクリーンアップ
- 重要な作業は定期的にコミット

### 3. Resource Management
- 同時に管理するタスク数を50以下に保つ
- 不要なワークツリーは定期的に削除
- ディスク容量を監視

### 4. Configuration Management
- チーム開発では共通の設定ファイルを使用
- カスタム設定は文書化
- 設定変更後は動作確認

## Getting Help

### Command Help
```bash
# 全体的なヘルプ
wata --help

# 特定コマンドのヘルプ
wata start --help
wata attach --help
wata config --help
```

### Version Information
```bash
# バージョン確認
wata --version
```

### Support
- **Issues**: [GitHub Issues](https://github.com/your-org/wata/issues)
- **Documentation**: [Wiki](https://github.com/your-org/wata/wiki)
- **Community**: [Discussions](https://github.com/your-org/wata/discussions)