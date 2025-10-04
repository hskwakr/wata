
# Implementation Plan: Git Worktree & Tmux Task Manager (wata)

**Branch**: `001-why-tmux-tmux` | **Date**: 2025-01-27 | **Spec**: `/specs/001-why-tmux-tmux/spec.md`
**Input**: Feature specification from `/specs/001-why-tmux-tmux/spec.md`

## Execution Flow (/plan command scope)
```
1. Load feature spec from Input path
   → If not found: ERROR "No feature spec at {path}"
2. Fill Technical Context (scan for NEEDS CLARIFICATION)
   → Detect Project Type from file system structure or context (web=frontend+backend, mobile=app+api)
   → Set Structure Decision based on project type
3. Fill the Constitution Check section based on the content of the constitution document.
4. Evaluate Constitution Check section below
   → If violations exist: Document in Complexity Tracking
   → If no justification possible: ERROR "Simplify approach first"
   → Update Progress Tracking: Initial Constitution Check
5. Execute Phase 0 → research.md
   → If NEEDS CLARIFICATION remain: ERROR "Resolve unknowns"
6. Execute Phase 1 → contracts, data-model.md, quickstart.md, agent-specific template file (e.g., `CLAUDE.md` for Claude Code, `.github/copilot-instructions.md` for GitHub Copilot, `GEMINI.md` for Gemini CLI, `QWEN.md` for Qwen Code or `AGENTS.md` for opencode).
7. Re-evaluate Constitution Check section
   → If new violations: Refactor design, return to Phase 1
   → Update Progress Tracking: Post-Design Constitution Check
8. Plan Phase 2 → Describe task generation approach (DO NOT create tasks.md)
9. STOP - Ready for /tasks command
```

**IMPORTANT**: The /plan command STOPS at step 7. Phases 2-4 are executed by other commands:
- Phase 2: /tasks command creates tasks.md
- Phase 3-4: Implementation execution (manual or via tools)

## Summary
Git worktreeとtmuxセッションを自動管理するCLIツール。`wata start <task_name>`でタスク専用のワークツリーとtmuxセッションを作成し、`wata attach <task_name>`で既存セッションに接続する。POSIX互換シェルスクリプトで実装し、設定ファイル（~/.wt.config.yaml）による柔軟なワークツリー配置をサポート。

## Technical Context
**Language/Version**: POSIX互換シェルスクリプト (bash 4.0+)  
**Primary Dependencies**: Git 2.0+, tmux 2.0+, YAML parser (yq or python-yaml)  
**Storage**: ファイルシステム（ワークツリー、設定ファイル）  
**Testing**: bats-core, bats-assert, bats-support, bats-file  
**Target Platform**: Linux/macOS (POSIX互換環境)  
**Project Type**: single (CLIツール)  
**Performance Goals**: コマンド実行10秒以内、50タスク同時管理  
**Constraints**: POSIX互換性、shellcheck準拠、シンプルな設定管理  
**Scale/Scope**: 個人開発者向け、中規模リポジトリ対応

## Constitution Check
*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

**実装言語**: ✅ POSIX互換シェルスクリプト（憲法要件準拠）
**コード品質ツール**: ✅ shellcheck, shfmt（憲法要件準拠）
**テストフレームワーク**: ✅ bats-core（憲法要件準拠）
**コーディング規約**: ✅ シバン行、安全性設定、命名規則（憲法要件準拠）
**パフォーマンス要件**: ✅ 基本コマンド1秒以内、初期化3秒以内（憲法要件準拠）
**静的解析**: ✅ shellcheck全警告レベル対応（憲法要件準拠）

**憲法違反**: なし

## Project Structure

### Documentation (this feature)
```
specs/[###-feature]/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (/plan command)
├── data-model.md        # Phase 1 output (/plan command)
├── quickstart.md        # Phase 1 output (/plan command)
├── contracts/           # Phase 1 output (/plan command)
└── tasks.md             # Phase 2 output (/tasks command - NOT created by /plan)
```

### Source Code (repository root)
```
src/
├── bin/
│   └── wata                    # メインCLIスクリプト
├── lib/
│   ├── config.sh              # 設定ファイル管理
│   ├── git.sh                 # Git worktree操作
│   ├── tmux.sh                # tmuxセッション管理
│   ├── utils.sh               # 共通ユーティリティ
│   └── validation.sh          # 入力検証
└── tests/
    ├── unit/                  # ユニットテスト
    ├── integration/           # 統合テスト
    └── fixtures/              # テスト用データ
```

**Structure Decision**: Single project structure for CLIツール。メインスクリプトは`src/bin/`、機能別モジュールは`src/lib/`、テストは`src/tests/`に配置。POSIX互換性を保つため、単一のbashスクリプトとして配布可能な構造。

## Phase 0: Outline & Research
1. **Extract unknowns from Technical Context** above:
   - For each NEEDS CLARIFICATION → research task
   - For each dependency → best practices task
   - For each integration → patterns task

2. **Generate and dispatch research agents**:
   ```
   For each unknown in Technical Context:
     Task: "Research {unknown} for {feature context}"
   For each technology choice:
     Task: "Find best practices for {tech} in {domain}"
   ```

3. **Consolidate findings** in `research.md` using format:
   - Decision: [what was chosen]
   - Rationale: [why chosen]
   - Alternatives considered: [what else evaluated]

**Output**: research.md with all NEEDS CLARIFICATION resolved

## Phase 1: Design & Contracts
*Prerequisites: research.md complete*

1. **Extract entities from feature spec** → `data-model.md`:
   - Entity name, fields, relationships
   - Validation rules from requirements
   - State transitions if applicable

2. **Generate API contracts** from functional requirements:
   - For each user action → endpoint
   - Use standard REST/GraphQL patterns
   - Output OpenAPI/GraphQL schema to `/contracts/`

3. **Generate contract tests** from contracts:
   - One test file per endpoint
   - Assert request/response schemas
   - Tests must fail (no implementation yet)

4. **Extract test scenarios** from user stories:
   - Each story → integration test scenario
   - Quickstart test = story validation steps

5. **Update agent file incrementally** (O(1) operation):
   - Run `.specify/scripts/bash/update-agent-context.sh cursor`
     **IMPORTANT**: Execute it exactly as specified above. Do not add or remove any arguments.
   - If exists: Add only NEW tech from current plan
   - Preserve manual additions between markers
   - Update recent changes (keep last 3)
   - Keep under 150 lines for token efficiency
   - Output to repository root

**Output**: data-model.md, /contracts/*, failing tests, quickstart.md, agent-specific file

## Phase 2: Task Planning Approach
*This section describes what the /tasks command will do - DO NOT execute during /plan*

**Task Generation Strategy**:
- Load `.specify/templates/tasks-template.md` as base
- Generate tasks from Phase 1 design docs (contracts, data model, quickstart)
- Each CLI contract → contract test task [P]
- Each core module → implementation task [P]
- Each user story → integration test task
- Configuration management → setup and validation tasks

**Ordering Strategy**:
- TDD order: Tests before implementation
- Dependency order: Core modules before CLI interface
- Configuration before main functionality
- Mark [P] for parallel execution (independent files)

**Task Categories**:
1. **Setup & Configuration** (5 tasks): プロジェクト構造、設定ファイル管理
2. **Core Modules** (8 tasks): ユーティリティ、検証、Git操作、tmux操作
3. **CLI Interface** (6 tasks): メインスクリプト、コマンド処理
4. **Testing** (8 tasks): ユニットテスト、統合テスト、契約テスト
5. **Documentation** (3 tasks): マニュアル、README更新

**Estimated Output**: 30-35 numbered, ordered tasks in tasks.md

**IMPORTANT**: This phase is executed by the /tasks command, NOT by /plan

## Phase 3+: Future Implementation
*These phases are beyond the scope of the /plan command*

**Phase 3**: Task execution (/tasks command creates tasks.md)  
**Phase 4**: Implementation (execute tasks.md following constitutional principles)  
**Phase 5**: Validation (run tests, execute quickstart.md, performance validation)

## Complexity Tracking
*Fill ONLY if Constitution Check has violations that must be justified*

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |


## Progress Tracking
*This checklist is updated during execution flow*

**Phase Status**:
- [x] Phase 0: Research complete (/plan command)
- [x] Phase 1: Design complete (/plan command)
- [x] Phase 2: Task planning complete (/plan command - describe approach only)
- [ ] Phase 3: Tasks generated (/tasks command)
- [ ] Phase 4: Implementation complete
- [ ] Phase 5: Validation passed

**Gate Status**:
- [x] Initial Constitution Check: PASS
- [x] Post-Design Constitution Check: PASS
- [x] All NEEDS CLARIFICATION resolved
- [x] Complexity deviations documented

---
*Based on Constitution v2.1.1 - See `/memory/constitution.md`*
