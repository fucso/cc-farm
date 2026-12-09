#!/usr/bin/env bash
# 定義ファイルのラベルと現在のリポジトリのラベルの差分を JSON で出力する。--apply のときは差分を適用する。
# 使い方: sync.sh [--apply]
set -euo pipefail
dir=$(cd "$(dirname "$0")/.." && pwd)
desired=$(jq -s add "$dir"/labels/*.json)
current=$(gh api 'repos/{owner}/{repo}/labels?per_page=100' --paginate --jq '.[] | {name, description}' | jq -s .)
plan=$(jq -n --argjson desired "$desired" --argjson current "$current" '
  ($current | map({key: .name, value: (.description // "")}) | from_entries) as $have
  | {
      create: [$desired[] | select($have[.name] == null)],
      update: [$desired[] | select($have[.name] != null and $have[.name] != .description)
               | {name, from: $have[.name], to: .description}]
    }')
if [ "${1:-}" = "--apply" ]; then
  while IFS= read -r label; do
    gh api -X POST 'repos/{owner}/{repo}/labels' -f name="$(jq -r .name <<< "$label")" -f description="$(jq -r .description <<< "$label")" > /dev/null
  done < <(jq -c '.create[]' <<< "$plan")
  while IFS= read -r label; do
    name=$(jq -r .name <<< "$label")
    gh api -X PATCH "repos/{owner}/{repo}/labels/$(jq -rn --arg n "$name" '$n | @uri')" -f description="$(jq -r .to <<< "$label")" > /dev/null
  done < <(jq -c '.update[]' <<< "$plan")
fi
echo "$plan"
