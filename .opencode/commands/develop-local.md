---
description: Execute one task in the current pre-created worktree using the current primary model.
agent: developer-local
subtask: true
---

Execute one task contract inside the current worktree.

Arguments must contain:

1. the task YAML path;
2. optionally, a review artifact path for a correction pass.

Do not create or switch worktrees. Verify that the current branch and worktree
match the task, then implement, verify, commit, push, and return the structured
completion report required by the developer-local agent.

$ARGUMENTS
