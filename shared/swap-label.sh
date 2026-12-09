#!/usr/bin/env bash
# Issue の farm:<namespace>: ラベルを指定のものに付け替える。他の namespace のラベルには触れない。
# 使い方: swap-label.sh <issue> <namespace> <value>   例: swap-label.sh 12 status in-progress
set -euo pipefail
issue=$1
namespace=$2
target="farm:$namespace:$3"
current=$(gh api "repos/{owner}/{repo}/issues/$issue/labels" --paginate --jq ".[].name | select(startswith(\"farm:$namespace:\"))")
gh api -X POST "repos/{owner}/{repo}/issues/$issue/labels" -f "labels[]=$target" > /dev/null
while IFS= read -r label; do
  if [ -n "$label" ] && [ "$label" != "$target" ]; then
    gh api -X DELETE "repos/{owner}/{repo}/issues/$issue/labels/${label//:/%3A}" > /dev/null
  fi
done <<< "$current"
