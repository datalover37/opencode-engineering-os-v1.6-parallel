.# Python Utility Package Implementation Plan

Goal: add two independent Python utility modules under `src/` with matching `unittest` coverage under `tests/`.

Architecture:
- `src/calculator.py` provides a tiny arithmetic API with no dependency on formatter code.
- `src/formatter.py` provides a tiny presentation-oriented formatting API with no dependency on calculator code.
- Each module is delivered and reviewed from its own task branch/worktree, while the shared verification contract remains `python3 -m unittest discover -s tests -v`.

Assumptions:
- Because the feature request does not define public APIs, T01 will implement `add`, `subtract`, `multiply`, and `divide` in `src/calculator.py`.
- T02 will implement `normalize_whitespace`, `title_case`, and `format_currency` in `src/formatter.py`.
- No package bootstrap or repo-wide config changes are allowed; each test file must remain self-sufficient within its owned path.

Verification:
- Project verification command: `python3 -m unittest discover -s tests -v`
- Task hygiene: `git diff --check`, `git status --short`, `git rev-parse HEAD`

Task plan:
1. `T01` (`.opencode/tasks/T01-calculator.yaml`)
   - Own `src/calculator.py` and `tests/test_calculator.py` only.
   - Implement arithmetic helpers and `unittest` coverage, including zero-division behavior.
2. `T02` (`.opencode/tasks/T02-formatter.yaml`)
   - Own `src/formatter.py` and `tests/test_formatter.py` only.
   - Implement string/value formatting helpers and `unittest` coverage for whitespace normalization, title-casing, and currency formatting.

Dependency order:
- `T01` and `T02` are independent and have no task-to-task dependency.

Parallel safety proof:
- Parallel group `G1` is safe because `T01` and `T02` use distinct branches, distinct worktrees, and non-overlapping owned paths.
- There is no mutable shared interface between the tasks; the only shared contract is the frozen repository-level test command.

Risks and notes:
- The repository currently has no existing Python package scaffolding, so implementations must avoid requiring edits outside their owned files.
- Future worktree preparation requires committed planning artifacts and a clean tracked Git state.
