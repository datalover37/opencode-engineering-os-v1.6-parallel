---
name: local-worktree-delivery
description: Deliver one task safely from an already prepared task worktree in a dedicated parallel OpenCode session.
compatibility: opencode
metadata:
  owner: engineering-os
  version: "1.0"
---

# Local worktree delivery

This skill is for Pattern 2: one OpenCode session per task worktree.

## Before editing

1. Read the task and optional review artifact completely.
2. Run `pwd`, `git rev-parse --show-toplevel`, `git branch --show-current`, and
   `git status --short`.
3. Confirm the current branch exactly matches the task contract.
4. Confirm the current worktree path corresponds to the contract.
5. Confirm there are no unrelated dirty files.
6. Run baseline verification when defined.

Do not create a nested worktree and do not switch branches.

## Coordination rules

- One task worktree has exactly one active developer session.
- Parallel tasks must use different branches and worktree directories.
- Respect `scope.allowed_paths`; do not edit shared files owned by another task.
- Treat committed task contracts and frozen interfaces as the source of truth.
- When a dependency is not yet integrated, use only the interface stated in the
  task contract; do not inspect or merge the dependent task branch unless the
  contract explicitly requires it.
- Stop with `BLOCKED` when two tasks require incompatible edits to the same
  file or when the contract is stale.

## Completion

1. Run all final verification commands.
2. Run `git diff --check`.
3. Inspect the complete diff and status.
4. Stage only intended files.
5. Commit with a conventional commit message.
6. Push the current task branch without force.
7. Return the exact full SHA and evidence.
