# Upgrade from v1.5

Pattern 2 does not replace Pattern 1.5. It adds a second developer execution
mode while preserving planning, review, and integration.

Files added:

```text
.opencode/agents/developer-local.md
.opencode/commands/develop-local.md
.opencode/commands/develop-local-deepseek.md
.opencode/commands/develop-local-glm.md
.opencode/skills/local-worktree-delivery/SKILL.md
scripts/task-yaml.sh
scripts/parallel-prepare.sh
scripts/parallel-status.sh
scripts/parallel-remove.sh
docs/PARALLEL.md
```

Files changed:

```text
.opencode/agents/leader.md
.opencode/templates/task.yaml
AGENTS.md
README.md
```

Migration steps:

1. Copy the added files into the v1.5 repository.
2. Merge the changed-file sections or replace them if no local customization
   exists.
3. Replace the model placeholders in the new local command files.
4. Commit all `.opencode` artifacts before creating task worktrees.
5. Test with two non-overlapping tasks using `docs/PARALLEL.md`.
