#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=task-yaml.sh
source "$script_dir/task-yaml.sh"

if (($# == 0)); then
  echo "Usage: scripts/parallel-status.sh TASK.yaml [TASK.yaml ...]" >&2
  exit 2
fi

root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "ERROR: not inside a Git repository" >&2
  exit 1
}
cd "$root"

printf '%-8s %-30s %-34s %-8s %-12s %s\n' "TASK" "BRANCH" "WORKTREE" "STATE" "DIRTY" "HEAD"

for task in "$@"; do
  task_id=$(read_task_scalar "$task" task_id)
  branch=$(read_task_scalar "$task" branch)
  worktree=$(read_task_scalar "$task" worktree)

  state="missing"
  dirty="-"
  head="-"

  if [[ -d "$worktree" ]] && git -C "$worktree" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    actual_branch=$(git -C "$worktree" branch --show-current)
    if [[ "$actual_branch" == "$branch" ]]; then
      state="ready"
    else
      state="wrong-branch"
    fi
    if [[ -n $(git -C "$worktree" status --porcelain) ]]; then
      dirty="yes"
    else
      dirty="no"
    fi
    head=$(git -C "$worktree" rev-parse --short HEAD)
  fi

  printf '%-8s %-30s %-34s %-8s %-12s %s\n' "$task_id" "$branch" "$worktree" "$state" "$dirty" "$head"
done
