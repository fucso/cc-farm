#!/usr/bin/env bash
# PR のブランチをチェックアウトし、対象の Issue を着手状態にして、取り込む依存先の PR を決める。
# マージ先が closed になった依存先のブランチであれば、マージ先を既定ブランチに付け替える。
# 出力: 1行目に Issue 番号、2行目以降に PR のマージ先（base）と依存先の PR の JSON
# 使い方: start.sh <pr>
set -euo pipefail
pr=$1
dir=$(dirname "$0")
# PR が閉じる Issue は、GraphQL が 403 の場合は PR 本文の Closes から取得する。
issue=$("$dir/graphql-fallback.sh" "gh api repos/{owner}/{repo}/pulls/$pr --jq '(.body // \"\") | capture(\"Closes #(?<n>[0-9]+)\") | .n'" \
  gh pr view "$pr" --json closingIssuesReferences --jq '.closingIssuesReferences[0].number')
git fetch origin "$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)"
git checkout -B "$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .head.ref)" FETCH_HEAD
"$dir/swap-label.sh" "$issue" status in-progress
default=$(gh api "repos/{owner}/{repo}" --jq .default_branch)
base=$(gh api "repos/{owner}/{repo}/pulls/$pr" --jq .base.ref)
if [ "$base" != "$default" ] && [ -n "$(gh api "repos/{owner}/{repo}/pulls?state=closed&per_page=100" --paginate --jq ".[] | select(.head.ref == \"$base\") | .number")" ]; then
  gh api -X PATCH "repos/{owner}/{repo}/pulls/$pr" -f base="$default" > /dev/null
  base=$default
fi
echo "$issue"
deps=$("$dir/dependency-prs.sh" "$issue")
jq -n --arg base "$base" --argjson dependencies "$deps" '{base: $base, dependencies: $dependencies}'
