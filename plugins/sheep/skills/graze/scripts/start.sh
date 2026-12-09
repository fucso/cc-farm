#!/usr/bin/env bash
# ブランチを作成してチェックアウトし、Issue を着手状態にして、PR のマージ先と取り込む依存先の PR を決める。
# GraphQL が使えれば Issue に紐付けて作成し、403 の場合は git で作成する（紐付けは PR の Closes に任せる）。
# 出力: PR のマージ先（base）と、依存先の PR の JSON
# 使い方: start.sh <issue> <branch>
set -euo pipefail
issue=$1
branch=$2
dir=$(dirname "$0")
if ! error=$(gh issue develop "$issue" --name "$branch" --checkout 2>&1); then
  if ! grep -q "HTTP 403" <<< "$error"; then
    echo "$error" >&2
    exit 1
  fi
  git checkout -B "$branch"
fi
"$dir/swap-label.sh" "$issue" status in-progress
default=$(gh api "repos/{owner}/{repo}" --jq .default_branch)
deps=$("$dir/dependency-prs.sh" "$issue")
base=$(jq -r --arg default "$default" '[.[] | select(.base == $default)][0].branch // $default' <<< "$deps")
jq -n --arg base "$base" --argjson dependencies "$deps" '{base: $base, dependencies: $dependencies}'
