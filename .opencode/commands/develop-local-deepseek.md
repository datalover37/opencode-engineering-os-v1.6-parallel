---
description: Execute one task in the current pre-created worktree using the configured DeepSeek model.
agent: developer-local
model: opencode/deepseek-v4-flash-free
subtask: true
---

Execute one task contract inside the current worktree.

Arguments must contain the task YAML path and may additionally contain a review
artifact path for a correction pass. Do not create or switch worktrees. Verify
the current branch/worktree match the contract, then implement, verify, commit,
push, and return the required structured completion report.

$ARGUMENTS
