#!/usr/bin/env bash
# Shared minimal reader for the flat scalar fields used by task contracts.
# This intentionally avoids requiring yq. It supports unquoted or simply
# quoted scalar values and is not a general YAML parser.

set -euo pipefail

read_task_scalar() {
  local file=$1
  local key=$2
  local value
  value=$(sed -nE "s/^[[:space:]]*${key}:[[:space:]]*['\"]?([^'\"#]+)['\"]?[[:space:]]*(#.*)?$/\1/p" "$file" | head -n 1)
  # Trim leading/trailing whitespace without xargs, which can reinterpret text.
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}
