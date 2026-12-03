#!/usr/bin/env bash
# Issue の farm:<namespace>: ラベルを指定のものに付け替える。他の namespace のラベルには触れない。
# 使い方: swap-label.sh <issue> <namespace> <value>   例: swap-label.sh 12 status in-progress
set -euo pipefail
issue=$1
namespace=$2
target="farm:$namespace:$3"
current=$(gh issue view "$issue" --json labels --jq ".labels[].name | select(startswith(\"farm:$namespace:\"))")
args=(--add-label "$target")
while IFS= read -r label; do
  if [ -n "$label" ] && [ "$label" != "$target" ]; then
    args+=(--remove-label "$label")
  fi
done <<< "$current"
gh issue edit "$issue" "${args[@]}"
