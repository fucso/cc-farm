#!/usr/bin/env bash
# 定義ファイルのラベルと現在のリポジトリのラベルの差分（変更計画）を JSON で出力する。
# --apply のときは、現在の差分が渡された変更計画と一致する場合だけ適用する。一致しなければ何も変えずに失敗する。
# ラベル名は GitHub と同じく大文字小文字を区別せずに照合し、更新では名前も定義に合わせる。
# 使い方: sync.sh [--apply <plan-file>]
set -euo pipefail
dir=$(cd "$(dirname "$0")/.." && pwd)
desired=$(jq -s add "$dir"/labels/*.json)
current=$(gh api 'repos/{owner}/{repo}/labels?per_page=100' --paginate --jq '.[] | {name, description}' | jq -s .)
plan=$(jq -n --argjson desired "$desired" --argjson current "$current" '
  ($current | map({key: (.name | ascii_downcase), value: {name, description: (.description // "")}}) | from_entries) as $have
  | {
      create: [$desired[] | select($have[.name | ascii_downcase] == null)],
      update: [$desired[] | $have[.name | ascii_downcase] as $h
               | select($h != null and ($h.name != .name or $h.description != .description))
               | {name, from: $h, to: {name, description}}]
    }')
if [ "${1:-}" = "--apply" ]; then
  if ! jq -e --argjson plan "$plan" '. == $plan' "$2" > /dev/null; then
    echo "変更計画の作成後にラベルが変わった。計画を作り直す。" >&2
    exit 1
  fi
  while IFS= read -r label; do
    gh api -X POST 'repos/{owner}/{repo}/labels' -f name="$(jq -r .name <<< "$label")" -f description="$(jq -r .description <<< "$label")" > /dev/null
  done < <(jq -c '.create[]' <<< "$plan")
  while IFS= read -r label; do
    gh api -X PATCH "repos/{owner}/{repo}/labels/$(jq -r '.from.name | @uri' <<< "$label")" \
      -f new_name="$(jq -r .to.name <<< "$label")" -f description="$(jq -r .to.description <<< "$label")" > /dev/null
  done < <(jq -c '.update[]' <<< "$plan")
fi
echo "$plan"
