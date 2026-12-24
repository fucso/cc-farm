#!/usr/bin/env bash
# 取り込み済みのブランチをまとめて（atomic に）push し、base を1つ下の PR のブランチに付け替えて、Stack を作る（または一番上に足す）。
# 一番下の PR の base は変えない。
# 使い方: stack-publish.sh <plan-file>
set -euo pipefail
plan=$1
status=$(jq -r .status "$plan")
changed=()
for b in $(jq -r '.stack[].branch' "$plan"); do
  if ! git merge-base --is-ancestor "$b" "origin/$b"; then changed+=("$b"); fi
done
[ "${#changed[@]}" -eq 0 ] || git push --atomic origin "${changed[@]}" >&2
count=$(jq '.stack | length' "$plan")
for i in $(seq 1 $((count - 1))); do
  pr=$(jq -r ".stack[$i].pr" "$plan")
  below=$(jq -r ".stack[$((i - 1))].branch" "$plan")
  gh api -X PATCH "repos/{owner}/{repo}/pulls/$pr" -f base="$below" > /dev/null
done
if [ "$status" = create ]; then
  args=()
  for pr in $(jq -r '.stack[].pr' "$plan"); do args+=(-F "pull_requests[]=$pr"); done
  gh api -X POST "repos/{owner}/{repo}/stacks" "${args[@]}" > /dev/null
else
  args=()
  for pr in $(jq -r '.add[]' "$plan"); do args+=(-F "pull_requests[]=$pr"); done
  gh api -X POST "repos/{owner}/{repo}/stacks/$(jq -r .stackNumber "$plan")/add" "${args[@]}" > /dev/null
fi
