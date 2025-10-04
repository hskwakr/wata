# Feature Specification: Git Worktree & Tmux Task Manager (wata)

**Feature Branch**: `001-why-tmux-tmux`  
**Created**: 2025-09-28  
**Status**: Draft  

## User Scenarios & Testing

### Primary User Story
開発者は、複数のタスクを並行して作業する際に、`wata start <task_name>`コマンドを実行するだけで、タスク専用のGit worktreeとtmuxセッションが自動的に作成され、すぐに作業を開始できます。

### Acceptance Scenarios
1. **Given** Gitリポジトリ内で、**When** `wata start new-task`を実行すると、**Then** 以下が自動的に作成される：
   - `$HOME/.wt/<repo_name>/new-task`にワークツリー
   - `wt/new-task`ブランチ
   - `<repo_name>/new-task`という名前のtmuxセッション

2. **Given** 既存のタスクがある状態で、**When** `wata start existing-task`を実行すると、**Then** 既存のワークツリーとtmuxセッションが再利用される

3. **Given** アクティブなtmuxセッションがある状態で、**When** `wata attach task-name`を実行すると、**Then** 既存のセッションに接続される

### Edge Cases
- 非Gitリポジトリで実行した場合は明示的なエラーメッセージを表示
- 未コミットの変更がある場合の競合回避
- tmuxセッション名の衝突時はエラーメッセージを表示して終了
- 既存のワークツリーが存在する状態で`wata start`を実行した場合は、再利用/新規作成の選択を促す
- 再利用選択時に既存ワークツリーの状態に問題がある場合は適切なエラーメッセージを表示
- 新規作成選択時に既存ワークツリーの削除/バックアップを選択させる

## Requirements

### Functional Requirements
- **FR-001**: システムはGitリポジトリ内でのみ動作し、非Git環境では適切なエラーメッセージを表示しなければならない
- **FR-002**: システムは`wata start <task_name>`コマンドで以下を自動実行しなければならない：
  - タスク専用のGit worktreeの作成/再利用
  - 対応するtmuxセッションの作成/再接続
- **FR-003**: タスク名は`[a-z0-9-]+`の形式に制限されなければならない（アンダースコアとドットは使用不可）
- **FR-004**: ワークツリーは`$HOME/.wt/<repo_name>/<task_name>`の形式で作成されなければならない（デフォルト）
- **FR-004-1**: ユーザーは`~/.wt.config.yaml`設定ファイルでワークツリーベースディレクトリを変更できる機能を提供しなければならない（設定ファイルが存在しない場合はデフォルト値を使用）
- **FR-004-2**: 設定ファイルはYAML形式で`wt_dir: /path/to/dir`の形式で指定されなければならない
- **FR-005**: ブランチは`wt/<task_name>`の形式で作成されなければならない
- **FR-005-1**: ブランチは現在のブランチから作成されなければならない（デフォルト）
- **FR-005-2**: ユーザーは`--base <branch_name>`オプションで作成元のブランチを指定できなければならない
- **FR-006**: tmuxセッション名は`<repo_name>/<task_name>`の形式でなければならない
- **FR-007**: システムは`wata attach <task_name>`コマンドで既存セッションへの接続を提供しなければならない
- **FR-008**: システムは`wata list`コマンドで管理中のタスク一覧を表示しなければならない
- **FR-009**: システムは`wata stop <task_name>`コマンドでtmuxセッションの終了のみを行わなければならない（ワークツリーとブランチは保持）
- **FR-010**: システムは既存のワークツリーが存在する状態で`wata start <task_name>`を実行した場合、ユーザーに再利用/新規作成の選択を促さなければならない
- **FR-011**: システムは`--reuse`または`--recreate`オプションで事前に動作を指定できる機能を提供しなければならない
- **FR-012**: オプションが指定されていない場合は対話式プロンプトで選択を求める機能を提供しなければならない
- **FR-013**: `--reuse`オプション選択時は既存のワークツリーとブランチをそのまま使用し、tmuxセッションのみ新規作成しなければならない
- **FR-014**: 再利用前に既存ワークツリーの状態を確認し、問題がある場合は適切なエラーメッセージを表示して処理を中断しなければならない
- **FR-015**: `--recreate`オプション選択時は既存ワークツリーの削除/バックアップをユーザーに選択させ、その後新規作成しなければならない
- **FR-016**: バックアップ選択時は既存ワークツリーを`<task_name>.backup.<timestamp>`形式でリネームしなければならない

### Non-Functional Requirements
- **NFR-001**: `wata start`コマンドは10秒以内で完了しなければならない
- **NFR-002**: システムは過去2年間の安定版のGitとtmuxをサポートしなければならない
- **NFR-003**: システムは同時に50タスク以下を管理できる性能を提供しなければならない
- **NFR-004**: システムはエラー、警告、情報レベルのログを記録しなければならない

### Key Entities
- **Task**: タスク名、対応するワークツリーパス、ブランチ名、tmuxセッション名を持つ作業単位
- **Repository**: Gitリポジトリのルートパス、リポジトリ名を持つ作業対象
- **WorkTree**: タスクごとの作業ディレクトリ、対応するブランチ情報を持つGitワークツリー
- **TmuxSession**: タスクに対応するtmuxセッション名、状態情報を持つ作業環境

## Clarifications

### Session 2025-09-29
- Q: wata stopコマンドの動作範囲について？ → A: tmuxセッションの終了のみ
- Q: タスク名に使用できる文字の制限について？ → A: [a-z0-9-]のみに制限（より厳格に）
- Q: ワークツリー作成時のデフォルトブランチについて？ → A: 現在のブランチがデフォルト、ユーザー指定も可能
- Q: direnvを完全に無視するか、代替手段を用意するか？ → A: direnvサポートを完全に削除
- Q: ワークツリー作成時の環境設定について要件は？ → A: 環境設定は不要、手動設定

### Session 2025-01-27
- Q: wata stop後に同じタスク名でstartした場合のワークツリー・ブランチ動作について？ → A: ユーザーに選択を促す（再利用/新規作成の確認）
- Q: 再利用/新規作成選択の操作形式について？ → A: オプション優先、なければ対話
- Q: 再利用選択時の具体的動作について？ → A: 既存ワークツリー・ブランチをそのまま使用、状態確認して問題があればエラー
- Q: 新規作成選択時の既存ワークツリー処理について？ → A: ユーザーに削除/バックアップの選択を促す
- Q: バックアップ選択時の具体的処理方法について？ → A: 既存ワークツリーを<task_name>.backup.<timestamp>形式でリネーム
- Q: wata startコマンドの実行時間について、どの程度の応答性を期待しますか？ → A: 10秒以内で完了
- Q: Gitとtmuxの最小バージョン要件について、どの程度の互換性を保証しますか？ → A: 過去2年間の安定版をサポート
- Q: tmuxセッション名の衝突が発生した場合、どのような対処を行いますか？ → A: エラーメッセージを表示して終了
- Q: 同時に管理できるタスク数の上限について、どの程度を想定しますか？ → A: 50タスク以下
- Q: システムの動作状況を把握するためのログレベルについて、どの程度の詳細さが必要ですか？ → A: エラー、警告、情報を記録
- Q: .wtディレクトリのデフォルト配置場所について？ → A: $HOME/.wt（ユーザーのホームディレクトリ）
- Q: .wtディレクトリの場所を変更する方法について？ → A: ~/.wt.config.yaml設定ファイルで指定（デフォルトは$HOME/.wt）
- Q: 設定ファイルが存在しない場合の動作について？ → A: デフォルト値を使用して正常動作（設定ファイルは任意）
- Q: 設定ファイルのYAML形式での具体的な設定項目について？ → A: wt_dirのみ（シンプル）

## Review & Acceptance Checklist

### Content Quality
- [x] No implementation details (languages, frameworks, APIs)
- [x] Focused on user value and business needs
- [x] Written for non-technical stakeholders
- [x] All mandatory sections completed

### Requirement Completeness
- [x] No [NEEDS CLARIFICATION] markers remain
- [x] Requirements are testable and unambiguous  
- [x] Success criteria are measurable
- [x] Scope is clearly bounded
- [x] Dependencies and assumptions identified

## Execution Status
- [x] User description parsed
- [x] Key concepts extracted
- [x] Ambiguities marked
- [x] User scenarios defined
- [x] Requirements generated
- [x] Entities identified
- [x] Review checklist passed