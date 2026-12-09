#!/usr/bin/env bash
# マージ先と、Issue の open な依存先の PR のブランチを、現在のブランチに取り込む。取り込んだ依存先の PR を JSON 配列で出力する。
# 使い方: merge-upstream.sh <issue> <base>   出力の形式は dependency-prs.sh と同じ
set -euo pipefail
issue=$1
base=$2
git fetch origin
git merge --no-edit "origin/$base" >&2
deps=$("$(dirname "$0")/dependency-prs.sh" "$issue")
while IFS= read -r branch; do
  git merge --no-edit "origin/$branch" >&2
done < <(jq -r '.[].branch' <<< "$deps")
echo "$deps"
