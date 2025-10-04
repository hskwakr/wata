# Tasks: Git Worktree & Tmux Task Manager (wata)

**Input**: Design documents from `/specs/001-why-tmux-tmux/`
**Prerequisites**: plan.md (required), research.md, data-model.md, contracts/

## Execution Flow (main)
```
1. Load plan.md from feature directory
   → If not found: ERROR "No implementation plan found"
   → Extract: tech stack, libraries, structure
2. Load optional design documents:
   → data-model.md: Extract entities → model tasks
   → contracts/: Each file → contract test task
   → research.md: Extract decisions → setup tasks
3. Generate tasks by category:
   → Setup: project init, dependencies, linting
   → Tests: contract tests, integration tests
   → Core: models, services, CLI commands
   → Integration: DB, middleware, logging
   → Polish: unit tests, performance, docs
4. Apply task rules:
   → Different files = mark [P] for parallel
   → Same file = sequential (no [P])
   → Tests before implementation (TDD)
5. Number tasks sequentially (T001, T002...)
6. Generate dependency graph
7. Create parallel execution examples
8. Validate task completeness:
   → All contracts have tests?
   → All entities have models?
   → All endpoints implemented?
9. Return: SUCCESS (tasks ready for execution)
```

## Format: `[ID] [P?] Description`
- **[P]**: Can run in parallel (different files, no dependencies)
- Include exact file paths in descriptions

## Path Conventions
- **Single project**: `src/`, `tests/` at repository root
- Paths based on plan.md structure: `src/bin/`, `src/lib/`, `src/tests/`

## Phase 3.1: Setup
- [ ] T001 Create project structure per implementation plan (src/bin/, src/lib/, src/tests/)
- [ ] T002 Initialize bash project with POSIX compatibility setup
- [ ] T003 [P] Configure shellcheck and shfmt for code quality
- [ ] T004 [P] Setup bats testing framework with bats-assert and bats-support
- [ ] T005 [P] Create Makefile for build and test automation

## Phase 3.2: Tests First (TDD) ⚠️ MUST COMPLETE BEFORE 3.3
**CRITICAL: These tests MUST be written and MUST FAIL before ANY implementation**
- [ ] T006 [P] Contract test CLI start command in src/tests/contract/test_cli_start.bats
- [ ] T007 [P] Contract test CLI attach command in src/tests/contract/test_cli_attach.bats
- [ ] T008 [P] Contract test CLI list command in src/tests/contract/test_cli_list.bats
- [ ] T009 [P] Contract test CLI config command in src/tests/contract/test_cli_config.bats
- [ ] T010 [P] Contract test Git operations in src/tests/contract/test_git_operations.bats
- [ ] T011 [P] Contract test tmux operations in src/tests/contract/test_tmux_operations.bats
- [ ] T012 [P] Contract test configuration management in src/tests/contract/test_config.bats
- [ ] T013 [P] Integration test complete workflow in src/tests/integration/test_workflow.bats

## Phase 3.3: Core Implementation (ONLY after tests are failing)
- [ ] T014 [P] Utility functions in src/lib/utils.sh
- [ ] T015 [P] Input validation functions in src/lib/validation.sh
- [ ] T016 [P] Configuration management in src/lib/config.sh
- [ ] T017 [P] Git operations module in src/lib/git.sh
- [ ] T018 [P] tmux operations module in src/lib/tmux.sh
- [ ] T019 CLI main script structure in src/bin/wata (depends on T014-T018)
- [ ] T020 CLI start command implementation (depends on T019, T015, T016, T017, T018)
- [ ] T021 CLI attach command implementation (depends on T019, T015, T016, T018)
- [ ] T022 CLI stop command implementation (depends on T019, T015, T016, T018)
- [ ] T023 CLI list command implementation (depends on T019, T015, T016, T017, T018)
- [ ] T024 CLI config command implementation (depends on T019, T015, T016)

## Phase 3.4: Integration
- [ ] T025 Connect configuration loading to all modules (depends on T020-T024)
- [ ] T026 Error handling and logging integration (depends on T020-T024)
- [ ] T027 Session name collision detection (depends on T020-T024)
- [ ] T028 Worktree conflict resolution (depends on T020-T024)
- [ ] T029 Exit code standardization (depends on T020-T024)

## Phase 3.5: Polish
- [ ] T030 [P] Unit tests for utility functions in src/tests/unit/test_utils.bats
- [ ] T031 [P] Unit tests for validation in src/tests/unit/test_validation.bats
- [ ] T032 [P] Unit tests for configuration in src/tests/unit/test_config.bats
- [ ] T033 [P] Unit tests for Git operations in src/tests/unit/test_git.bats
- [ ] T034 [P] Unit tests for tmux operations in src/tests/unit/test_tmux.bats
- [ ] T035 Performance tests (<10s command execution)
- [ ] T036 [P] Update documentation in README.md
- [ ] T037 [P] Create man page for wata command
- [ ] T038 [P] Shell completion scripts (bash, zsh)
- [ ] T039 Remove code duplication and refactor
- [ ] T040 Run quickstart.md validation

## Dependencies

### Critical Path Dependencies
- Setup (T001-T005) before everything
- Tests (T006-T013) before implementation (T014-T024)
- Core modules (T014-T018) before CLI structure (T019)
- CLI structure (T019) before CLI commands (T020-T024)
- CLI commands (T020-T024) before integration (T025-T029)
- Integration (T025-T029) before polish (T030-T040)

### Detailed CLI Command Dependencies
- **T019**: Requires all core modules (T014-T018)
- **T020 (start)**: Requires T019 + all core modules (T015-T018)
- **T021 (attach)**: Requires T019 + validation, config, tmux (T015, T016, T018)
- **T022 (stop)**: Requires T019 + validation, config, tmux (T015, T016, T018)
- **T023 (list)**: Requires T019 + all core modules (T015-T018)
- **T024 (config)**: Requires T019 + validation, config (T015, T016)

### Integration Dependencies
- All integration tasks (T025-T029) require all CLI commands (T020-T024) to be complete
- Integration tasks can run in parallel as they modify different aspects of the system

## Parallel Execution Examples

### Phase 3.1 Setup (T003-T005 can run together):
```
Task: "Configure shellcheck and shfmt for code quality"
Task: "Setup bats testing framework with bats-assert and bats-support"
Task: "Create Makefile for build and test automation"
```

### Phase 3.2 Tests (T006-T013 can run together):
```
Task: "Contract test CLI start command in src/tests/contract/test_cli_start.bats"
Task: "Contract test CLI attach command in src/tests/contract/test_cli_attach.bats"
Task: "Contract test CLI list command in src/tests/contract/test_cli_list.bats"
Task: "Contract test CLI config command in src/tests/contract/test_cli_config.bats"
Task: "Contract test Git operations in src/tests/contract/test_git_operations.bats"
Task: "Contract test tmux operations in src/tests/contract/test_tmux_operations.bats"
Task: "Contract test configuration management in src/tests/contract/test_config.bats"
Task: "Integration test complete workflow in src/tests/integration/test_workflow.bats"
```

### Phase 3.3 Core Modules (T014-T018 can run together):
```
Task: "Utility functions in src/lib/utils.sh"
Task: "Input validation functions in src/lib/validation.sh"
Task: "Configuration management in src/lib/config.sh"
Task: "Git operations module in src/lib/git.sh"
Task: "tmux operations module in src/lib/tmux.sh"
```

### Phase 3.5 Polish Tests (T030-T034 can run together):
```
Task: "Unit tests for utility functions in src/tests/unit/test_utils.bats"
Task: "Unit tests for validation in src/tests/unit/test_validation.bats"
Task: "Unit tests for configuration in src/tests/unit/test_config.bats"
Task: "Unit tests for Git operations in src/tests/unit/test_git.bats"
Task: "Unit tests for tmux operations in src/tests/unit/test_tmux.bats"
```

### Phase 3.4 Integration (T025-T029 can run together):
```
Task: "Connect configuration loading to all modules"
Task: "Error handling and logging integration"
Task: "Session name collision detection"
Task: "Worktree conflict resolution"
Task: "Exit code standardization"
```

### Phase 3.5 Documentation (T036-T038 can run together):
```
Task: "Update documentation in README.md"
Task: "Create man page for wata command"
Task: "Shell completion scripts (bash, zsh)"
```

## Notes
- [P] tasks = different files, no dependencies
- Verify tests fail before implementing
- Commit after each task
- Avoid: vague tasks, same file conflicts
- Follow POSIX compatibility requirements from research.md
- Use yq for YAML parsing as decided in research.md
- Implement error handling with `set -euo pipefail` pattern

## Task Generation Rules
*Applied during main() execution*

1. **From Contracts**:
   - CLI contract → 4 contract test tasks [P] (start, attach, list, config)
   - Git contract → 1 contract test task [P]
   - tmux contract → 1 contract test task [P]
   - Config contract → 1 contract test task [P]
   
2. **From Data Model**:
   - Task entity → validation and core logic tasks
   - Repository entity → Git operations module
   - WorkTree entity → Git operations module
   - TmuxSession entity → tmux operations module
   - Configuration entity → config management module
   
3. **From User Stories**:
   - Complete workflow → integration test [P]
   - Quickstart scenarios → validation in T040

4. **Ordering**:
   - Setup → Tests → Core Modules → CLI Commands → Integration → Polish
   - Dependencies block parallel execution

## Validation Checklist
*GATE: Checked by main() before returning*

- [x] All contracts have corresponding tests (8 contract tests)
- [x] All entities have model/implementation tasks (5 core modules)
- [x] All tests come before implementation (TDD approach)
- [x] Parallel tasks truly independent (different files)
- [x] Each task specifies exact file path
- [x] No task modifies same file as another [P] task
- [x] CLI commands are sequential (all modify src/bin/wata)
- [x] Integration tests cover complete user workflows
- [x] Dependencies are clearly documented with specific task references
- [x] Critical path is clearly identified
- [x] File paths match project structure from plan.md
- [x] Task descriptions are specific and actionable
