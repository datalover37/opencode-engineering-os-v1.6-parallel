#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=task-yaml.sh
source "$script_dir/task-yaml.sh"

usage() {
  cat <<'USAGE'
Usage:
  scripts/parallel-prepare.sh TASK.yaml [TASK.yaml ...]

Creates or reuses one Git worktree per task and prints the command for starting
one OpenCode session in each worktree. Task YAML files must already be committed.
USAGE
}

if (($# == 0)); then
  usage >&2
  exit 2
fi

root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "ERROR: not inside a Git repository" >&2
  exit 1
}
cd "$root"

if ! git check-ignore -q .worktrees/; then
  echo "ERROR: .worktrees/ must be ignored before preparing parallel sessions" >&2
  exit 1
fi

if [[ -n $(git status --porcelain --untracked-files=no) ]]; then
  echo "ERROR: tracked files are dirty. Commit or stash them before preparing worktrees." >&2
  git status --short >&2
  exit 1
fi

if git remote get-url origin >/dev/null 2>&1; then
  git fetch origin --prune
fi

# macOS ships Bash 3.2, which supports indexed arrays but not associative
# arrays (`declare -A`). Keep duplicate tracking in newline-delimited strings
# so the script works with the system Bash as well as newer Bash versions.
seen_branches=$'\n'
seen_worktrees=$'\n'
launches=()

contains_line() {
  local haystack=$1
  local needle=$2

  case "$haystack" in
    *$'\n'"$needle"$'\n'*) return 0 ;;
    *) return 1 ;;
  esac
}

for task in "$@"; do
  if [[ ! -f "$task" ]]; then
    echo "ERROR: task file not found: $task" >&2
    exit 1
  fi

  if ! git ls-files --error-unmatch "$task" >/dev/null 2>&1; then
    echo "ERROR: task file is not tracked: $task" >&2
    exit 1
  fi

  if ! git diff --quiet -- "$task" || ! git diff --cached --quiet -- "$task"; then
    echo "ERROR: task file has uncommitted changes: $task" >&2
    exit 1
  fi

  task_id=$(read_task_scalar "$task" task_id)
  base_branch=$(read_task_scalar "$task" base_branch)
  branch=$(read_task_scalar "$task" branch)
  worktree=$(read_task_scalar "$task" worktree)

  if [[ -z "$task_id" || -z "$base_branch" || -z "$branch" || -z "$worktree" ]]; then
    echo "ERROR: task must define task_id, base_branch, branch, and worktree: $task" >&2
    exit 1
  fi

  if [[ "$branch" == "$base_branch" || "$branch" == "main" || "$branch" == "master" ]]; then
    echo "ERROR: unsafe task branch '$branch' in $task" >&2
    exit 1
  fi

  if [[ "$worktree" != .worktrees/* ]]; then
    echo "ERROR: worktree must be under .worktrees/: $worktree" >&2
    exit 1
  fi

  if contains_line "$seen_branches" "$branch"; then
    echo "ERROR: duplicate branch across tasks: $branch" >&2
    exit 1
  fi
  if contains_line "$seen_worktrees" "$worktree"; then
    echo "ERROR: duplicate worktree across tasks: $worktree" >&2
    exit 1
  fi
  seen_branches="${seen_branches}${branch}"$'\n'
  seen_worktrees="${seen_worktrees}${worktree}"$'\n'

  base_ref=$base_branch
  if git show-ref --verify --quiet "refs/remotes/origin/$base_branch"; then
    base_ref="origin/$base_branch"
  elif ! git rev-parse --verify --quiet "$base_branch^{commit}" >/dev/null; then
    echo "ERROR: base branch not found locally or on origin: $base_branch" >&2
    exit 1
  fi

  mkdir -p "$(dirname "$worktree")"

  existing_path=$(git worktree list --porcelain | awk -v b="refs/heads/$branch" '
    /^worktree / { path=substr($0,10) }
    /^branch / && substr($0,8)==b { print path; exit }
  ')

  if [[ -n "$existing_path" ]]; then
    expected=$(cd "$(dirname "$worktree")" && pwd)/$(basename "$worktree")
    actual=$(cd "$existing_path" && pwd)
    if [[ "$actual" != "$expected" ]]; then
      echo "ERROR: branch $branch is already checked out at $actual, expected $expected" >&2
      exit 1
    fi
    echo "REUSE $task_id  $branch  $worktree"
  elif [[ -e "$worktree" ]]; then
    echo "ERROR: path exists but is not the registered worktree for $branch: $worktree" >&2
    exit 1
  elif git show-ref --verify --quiet "refs/heads/$branch"; then
    git worktree add "$worktree" "$branch"
    echo "ADDED $task_id  $branch  $worktree"
  else
    git worktree add -b "$branch" "$worktree" "$base_ref"
    echo "ADDED $task_id  $branch  $worktree"
  fi

  launches+=("cd '$root/$worktree' && opencode")
done

printf '\nStart one terminal per task:\n'
for cmd in "${launches[@]}"; do
  printf '  %s\n' "$cmd"
done

printf '\nInside each OpenCode session run one of:\n'
printf '  /develop-local TASK_PATH\n'
printf '  /develop-local-deepseek TASK_PATH\n'
printf '  /develop-local-glm TASK_PATH\n'