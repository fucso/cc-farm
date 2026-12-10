#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、取り込む依存先の PR を決める。
# マージ先が closed になった依存先のブランチであれば、マージ先を既定ブランチに付け替える。
# 作業ブランチが PR のブランチと一致しない場合は、push せずに止まって非ゼロで終了する。
# 出力: Issue 番号、PR のマージ先（base）、依存先の PR の JSON
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
dir=$(dirname "$0")
issue=$(gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
branch=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)
git fetch origin "$branch" >&2
git checkout -B "$branch" --track "origin/$branch" >&2
"$dir/verify-branch.sh" mend "$issue" "$pr" >&2
"$dir/swap-label.sh" "$issue" status in-progress
default=$(gh api "repos/{owner}/{repo}" --jq .default_branch)
base=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .base.ref)
if [ "$base" != "$default" ] && [ -n "$(gh api "repos/{owner}/{repo}/pulls?state=closed&per_page=100" --paginate --jq ".[] | select(.head.ref == \"$base\") | .number")" ]; then
  gh api -X PATCH "repos/{owner}/{repo}/pulls/$pr" -f base="$default" > /dev/null
  base=$default
fi
deps=$("$dir/dependency-prs.sh" "$issue")
jq -n --argjson issue "$issue" --arg base "$base" --argjson dependencies "$deps" '{issue: $issue, base: $base, dependencies: $dependencies}'
