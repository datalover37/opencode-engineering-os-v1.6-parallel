#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=task-yaml.sh
source "$script_dir/task-yaml.sh"

if (($# == 0)); then
  echo "Usage: scripts/parallel-remove.sh TASK.yaml [TASK.yaml ...]" >&2
  exit 2
fi

root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "ERROR: not inside a Git repository" >&2
  exit 1
}
cd "$root"

for task in "$@"; do
  branch=$(read_task_scalar "$task" branch)
  worktree=$(read_task_scalar "$task" worktree)

  if [[ ! -d "$worktree" ]]; then
    echo "SKIP missing worktree: $worktree"
    continue
  fi

  actual_branch=$(git -C "$worktree" branch --show-current)
  if [[ "$actual_branch" != "$branch" ]]; then
    echo "ERROR: $worktree is on '$actual_branch', expected '$branch'" >&2
    exit 1
  fi

  if [[ -n $(git -C "$worktree" status --porcelain) ]]; then
    echo "ERROR: refusing to remove dirty worktree: $worktree" >&2
    git -C "$worktree" status --short >&2
    exit 1
  fi

  git worktree remove "$worktree"
  echo "REMOVED $worktree (branch retained: $branch)"
done
