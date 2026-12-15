#!/usr/bin/env bash
# Issue を作り直す。新しい Issue を起票してラベルを付け、元の Issue にリンクをコメントして closed（not planned）にする。
# 元の Issue に紐付く open なプルリクエストには、新しい Issue への Closes を追記する。新しい Issue の番号を JSON で出力する。
# 出力: {"issue":N}
# 使い方: rebuild.sh <issue> <title> <body-file> <idea|draft|ready> <ready|in-review|none>
set -euo pipefail
dir=$(dirname "$0")
issue=$1
title=$2
body_file=$3
type=$(gh api "repos/{owner}/{repo}/issues/$issue" --jq '.type.name // "Task"')
new=$("$dir/create.sh" "$title" "$body_file" "$type" | jq -r .issue)
"$dir/label.sh" "$new" "$4" "$5"
while IFS= read -r pr; do
  body=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq '.body // ""')
  gh api -X PATCH "repos/{owner}/{repo}/pulls/$pr" -f body="$body"$'\n\n'"Closes #$new" > /dev/null
done < <("$dir/open-prs.sh" "$issue" | jq -r '.[].number')
gh api -X POST "repos/{owner}/{repo}/issues/$issue/comments" -f body="<!-- farm:fold:rebuilt -->
farm 用に作り直した: #$new" > /dev/null
gh api -X PATCH "repos/{owner}/{repo}/issues/$issue" -f state=closed -f state_reason=not_planned > /dev/null
jq -n --argjson issue "$new" '{issue: $issue}'
