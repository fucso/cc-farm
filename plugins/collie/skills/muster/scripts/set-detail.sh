#!/usr/bin/env bash
# Issue の farm:detail: ラベルを指定のものに付け替える。ready のときは、ステータスが無ければ farm:status:ready も付ける。
# 使い方: set-detail.sh <issue> <idea|draft|ready>
set -euo pipefail
issue=$1
level=$2
target="farm:detail:$level"
labels=$(gh issue view "$issue" --json labels --jq '.labels[].name')
args=(--add-label "$target")
while IFS= read -r label; do
  if [[ "$label" == farm:detail:* && "$label" != "$target" ]]; then
    args+=(--remove-label "$label")
  fi
done <<< "$labels"
if [ "$level" = "ready" ] && ! grep -q '^farm:status:' <<< "$labels"; then
  args+=(--add-label "farm:status:ready")
fi
gh issue edit "$issue" "${args[@]}"
