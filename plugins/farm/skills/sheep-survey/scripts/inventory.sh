#!/usr/bin/env bash
# カバレッジの照合に使う、既存のタスク Issue（open / closed）とマージ済み PR の一覧を JSON で出力する。
# 構想 Issue（farm:kind:concept）は、タスク Issue から除く。
# 使い方: inventory.sh
set -euo pipefail
tasks=$(gh api 'repos/{owner}/{repo}/issues?state=all&per_page=100' --paginate \
  --jq '.[] | select(has("pull_request") | not) | {number, title, state, state_reason, labels: [.labels[].name]} | select(.labels | index("farm:kind:concept") | not)' | jq -s .)
merged=$(gh api 'repos/{owner}/{repo}/pulls?state=closed&per_page=100' --paginate \
  --jq '.[] | select(.merged_at != null) | {number, title, merged_at}' | jq -s .)
jq -n --argjson tasks "$tasks" --argjson mergedPrs "$merged" '{tasks: $tasks, mergedPrs: $mergedPrs}'
