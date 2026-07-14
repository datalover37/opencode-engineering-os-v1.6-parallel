# Pattern 2: parallel OpenCode sessions with Git worktrees

Pattern 2 is an execution mode layered on top of v1.5. The leader, task
contracts, independent review, and integration gate remain unchanged. Only the
developer execution step becomes parallel.

## Safety model

- One task = one branch = one worktree = one OpenCode session.
- Task contracts are committed before worktrees are created.
- Parallel tasks must have non-overlapping owned paths or a frozen interface.
- Developers never create nested worktrees or switch branches.
- Review remains independent and integration remains gated.

## 1. Plan two or more independent tasks

Start OpenCode from the main checkout:

```bash
opencode
# `oc` is also fine when it is your local alias.
```

Example request:

```text
/feature Build a small Python utility package with two independent modules.

T01 owns:
- src/calculator.py
- tests/test_calculator.py

T02 owns:
- src/formatter.py
- tests/test_formatter.py

Constraints:
- exactly two tasks;
- both use base branch main;
- both are parallel-safe in group G1;
- no task may edit the other task's files;
- verification: python3 -m unittest discover -s tests -v.
```

Review and commit the generated plan/task files:

```bash
git add .opencode/plans .opencode/tasks
git commit -m "docs: plan parallel utility feature"
git push
```

## 2. Prepare worktrees

Use the exact task filenames created by the leader:

```bash
scripts/parallel-prepare.sh \
  .opencode/tasks/T01-calculator.yaml \
  .opencode/tasks/T02-formatter.yaml
```

The script validates the task files, branch/worktree uniqueness, Git state, and
then prints one launch command per worktree.

## 3. Start one OpenCode session per worktree

Terminal A:

```bash
cd .worktrees/T01-calculator
opencode
```

Then:

```text
/develop-local-deepseek .opencode/tasks/T01-calculator.yaml
```

Terminal B:

```bash
cd .worktrees/T02-formatter
opencode
```

Then:

```text
/develop-local-glm .opencode/tasks/T02-formatter.yaml
```

Never run two developer sessions in the same worktree.

## 4. Observe progress from the main checkout

```bash
scripts/parallel-status.sh \
  .opencode/tasks/T01-calculator.yaml \
  .opencode/tasks/T02-formatter.yaml
```

## 5. Review independently

After each developer returns a pushed full SHA, run review from the main
checkout. Review can be sequential at first; this keeps review artifacts from
colliding.

```text
/review .opencode/tasks/T01-calculator.yaml agent/T01-calculator <SHA_T01> .opencode/reviews/T01-calculator.yaml
```

```text
/review .opencode/tasks/T02-formatter.yaml agent/T02-formatter <SHA_T02> .opencode/reviews/T02-formatter.yaml
```

When changes are requested, reopen the corresponding task worktree/session and
run the local developer command with the review artifact:

```text
/develop-local-glm .opencode/tasks/T01-calculator.yaml .opencode/reviews/T01-calculator.yaml
```

Commit approved review artifacts on the main checkout.

## 6. Integrate

Use the existing `/integrate` command with all approved task/review pairs and an
explicit merge order. Parallel development does not imply parallel integration.
The integrator should combine exact approved SHAs and run the full suite.

## 7. Clean up safely

After the integration branch or PR is complete and each worktree is clean:

```bash
scripts/parallel-remove.sh \
  .opencode/tasks/T01-calculator.yaml \
  .opencode/tasks/T02-formatter.yaml
```

The script removes worktrees but deliberately retains branches.
