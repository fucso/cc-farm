#!/usr/bin/env bash
# 定義ファイルのラベル（prefix + name に展開）を現在のリポジトリに適用し、作成・更新した差分を JSON で出力する。
# ラベル名は GitHub と同じく大文字小文字を区別せずに照合し、更新では名前も定義に合わせる。
# 使い方: sync.sh
set -euo pipefail
dir=$(cd "$(dirname "$0")/.." && pwd)
desired=$(jq '[.[] | .prefix as $p | .labels[] | {name: ($p + .name), description, color}]' "$dir/labels.json")
current=$(gh api 'repos/{owner}/{repo}/labels?per_page=100' --paginate --jq '.[] | {name, description, color}' | jq -s .)
plan=$(jq -n --argjson desired "$desired" --argjson current "$current" '
  ($current | map({key: (.name | ascii_downcase), value: {name, description: (.description // ""), color}}) | from_entries) as $have
  | {
      create: [$desired[] | select($have[.name | ascii_downcase] == null)],
      update: [$desired[] | $have[.name | ascii_downcase] as $h
               | select($h != null and ($h.name != .name or $h.description != .description or ($h.color | ascii_downcase) != (.color | ascii_downcase)))
               | {name, from: $h, to: {name, description, color}}]
    }')
while IFS= read -r label; do
  gh api -X POST 'repos/{owner}/{repo}/labels' -f name="$(jq -r .name <<< "$label")" -f description="$(jq -r .description <<< "$label")" -f color="$(jq -r .color <<< "$label")" > /dev/null
done < <(jq -c '.create[]' <<< "$plan")
while IFS= read -r label; do
  gh api -X PATCH "repos/{owner}/{repo}/labels/$(jq -r '.from.name | @uri' <<< "$label")" \
    -f new_name="$(jq -r .to.name <<< "$label")" -f description="$(jq -r .to.description <<< "$label")" -f color="$(jq -r .to.color <<< "$label")" > /dev/null
done < <(jq -c '.update[]' <<< "$plan")
echo "$plan"
