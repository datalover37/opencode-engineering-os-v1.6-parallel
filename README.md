# OpenCode Engineering OS v1.6 — Manual + Parallel Worktrees

A project-local multi-agent workflow for OpenCode with two execution modes:

- **Pattern 1.5:** manual sequential dispatch from the main checkout;
- **Pattern 2:** one OpenCode session per pre-created Git worktree for genuinely
  independent tasks.

It still avoids SDK orchestration, custom workflow engines, queues, parsers,
and nested OpenCode sessions.

## Core flow

```text
/feature
  → leader creates plan + task YAML
  → user reviews and commits artifacts
  → choose execution mode

Sequential:
  /develop-deepseek TASK

Parallel:
  scripts/parallel-prepare.sh TASK1 TASK2
  → terminal/worktree A: /develop-local-deepseek TASK1
  → terminal/worktree B: /develop-local-glm TASK2

Then:
  /review each exact commit
  /develop-* correction pass when needed
  /integrate approved commits
```

## What changed from v1.5

- Added `developer-local` for sessions already running inside a task worktree.
- Added `/develop-local`, `/develop-local-deepseek`, and `/develop-local-glm`.
- Added worktree preparation, status, and safe-removal scripts.
- Extended task contracts with execution and coordination metadata.
- Strengthened leader rules for parallel-safety decisions.
- Kept existing sequential commands fully available.

## Configure model commands

List exact model IDs:

```bash
opencode models
# or: oc models
```

Replace `REPLACE_DEEPSEEK_MODEL_ID` and `REPLACE_GLM_MODEL_ID` in both the
sequential and local command files:

```text
.opencode/commands/develop-deepseek.md
.opencode/commands/develop-glm.md
.opencode/commands/develop-local-deepseek.md
.opencode/commands/develop-local-glm.md
```

Check:

```bash
grep -R "REPLACE_" .opencode/commands
```

## Start

```bash
git init -b main
git add .
git commit -m "chore: initialize OpenCode Engineering OS"

git remote add origin git@github.com:<username>/<repo>.git
git push -u origin main

opencode
```

## Guides

- Sequential POC: [`docs/POC.md`](docs/POC.md)
- Parallel worktree POC: [`docs/PARALLEL.md`](docs/PARALLEL.md)

## Recommended operating model

Use Pattern 1.5 by default. Switch only a leader-approved parallel group to
Pattern 2. Keep review and integration explicit until the workflow is proven on
real projects.
