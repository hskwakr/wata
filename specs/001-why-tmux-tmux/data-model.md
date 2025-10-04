# Data Model: Git Worktree & Tmux Task Manager

**Date**: 2025-01-27  
**Branch**: `001-why-tmux-tmux`

## Core Entities

### Task
作業単位を表すエンティティ。各タスクは固有のワークツリーとtmuxセッションを持つ。

**Attributes**:
- `name` (string): タスク名 `[a-z0-9-]+`
- `repo_name` (string): Gitリポジトリ名
- `worktree_path` (string): ワークツリーの絶対パス
- `branch_name` (string): 対応するブランチ名 `wt/{task_name}`
- `tmux_session_name` (string): tmuxセッション名 `{repo_name}/{task_name}`
- `status` (enum): タスクの状態 `active|stopped|error`
- `created_at` (timestamp): 作成日時
- `updated_at` (timestamp): 最終更新日時

**Validation Rules**:
- タスク名は`[a-z0-9-]+`の形式のみ許可
- ワークツリーパスは存在するディレクトリを指す
- ブランチ名は`wt/`プレフィックス必須
- tmuxセッション名は一意である必要がある

**State Transitions**:
```
created → active (wata start)
active → stopped (wata stop)
stopped → active (wata start with reuse)
any → error (validation failure)
error → active (manual recovery)
```

### Repository
Gitリポジトリの情報を表すエンティティ。

**Attributes**:
- `name` (string): リポジトリ名（ディレクトリ名から推論）
- `root_path` (string): リポジトリのルートパス
- `git_url` (string): リモートURL（オプション）
- `current_branch` (string): 現在のブランチ名
- `is_valid` (boolean): Gitリポジトリとして有効かどうか

**Validation Rules**:
- ルートパスは存在するディレクトリを指す
- ルートパス内に`.git`ディレクトリが存在する
- 現在のブランチは実際に存在するブランチ名

### WorkTree
Git worktreeの情報を表すエンティティ。

**Attributes**:
- `path` (string): ワークツリーの絶対パス
- `branch_name` (string): 対応するブランチ名
- `is_clean` (boolean): 未コミットの変更がないか
- `last_commit` (string): 最新コミットハッシュ
- `repo_root` (string): 親リポジトリのパス

**Validation Rules**:
- パスは存在するディレクトリを指す
- ブランチ名は親リポジトリに存在する
- 親リポジトリとの関連性が正しい

### TmuxSession
tmuxセッションの情報を表すエンティティ。

**Attributes**:
- `name` (string): セッション名
- `status` (enum): セッション状態 `active|detached|attached`
- `windows` (array): ウィンドウ一覧
- `created_at` (timestamp): 作成日時
- `last_activity` (timestamp): 最終活動日時

**Validation Rules**:
- セッション名は一意である
- セッション名は有効なtmux識別子
- 状態は実際のtmuxセッション状態と一致

### Configuration
システム設定を表すエンティティ。

**Attributes**:
- `wt_base_dir` (string): ワークツリーのベースディレクトリ（デフォルト: $HOME/.wt）
- `config_file_path` (string): 設定ファイルのパス（デフォルト: ~/.wt.config.yaml）
- `log_level` (enum): ログレベル `error|warning|info|debug`
- `auto_cleanup` (boolean): 自動クリーンアップの有効/無効

**Validation Rules**:
- ベースディレクトリは書き込み可能なパス
- 設定ファイルは有効なYAML形式
- ログレベルは定義された値のみ

## Relationships

### Task ↔ Repository
- **Relationship**: Many-to-One
- **Description**: 複数のタスクが1つのリポジトリに属する
- **Constraints**: タスクのリポジトリ名は親リポジトリと一致

### Task ↔ WorkTree
- **Relationship**: One-to-One
- **Description**: 各タスクは1つのワークツリーを持つ
- **Constraints**: ワークツリーパスはタスク名に基づいて決定

### Task ↔ TmuxSession
- **Relationship**: One-to-One
- **Description**: 各タスクは1つのtmuxセッションを持つ
- **Constraints**: セッション名はタスク名とリポジトリ名から生成

### Configuration ↔ System
- **Relationship**: One-to-One
- **Description**: システム全体で1つの設定インスタンス
- **Constraints**: 設定は起動時に読み込まれ、実行中は変更されない

## Data Flow

### Task Creation Flow
1. タスク名の検証
2. リポジトリ情報の取得
3. ワークツリーパスの計算
4. ブランチ名の生成
5. tmuxセッション名の生成
6. エンティティの作成と関連付け

### Task Activation Flow
1. 既存タスクの検索
2. ワークツリー状態の確認
3. tmuxセッション状態の確認
4. 必要に応じてセッション作成/再接続
5. 状態の更新

### Configuration Loading Flow
1. デフォルト設定の初期化
2. 設定ファイルの存在確認
3. YAML解析と検証
4. 設定のマージと適用
5. 検証とエラーハンドリング

## Constraints & Business Rules

### Uniqueness Constraints
- タスク名はリポジトリ内で一意
- tmuxセッション名はシステム全体で一意
- ワークツリーパスはシステム全体で一意

### Referential Integrity
- タスクのワークツリーは実際に存在する
- タスクのtmuxセッションは実際に存在する
- ブランチは親リポジトリに存在する

### Business Rules
- 非Gitディレクトリではタスク作成不可
- 未コミット変更がある場合の適切な処理
- 既存リソースの再利用/再作成の選択
- エラー時の適切なクリーンアップ

## Data Persistence

### File System Storage
- ワークツリー: Git worktreeとして永続化
- 設定: YAMLファイルとして永続化
- メタデータ: 一時的なメモリ内管理

### State Management
- 実行時状態: メモリ内で管理
- 永続状態: ファイルシステムで管理
- 復旧: 起動時の状態再構築