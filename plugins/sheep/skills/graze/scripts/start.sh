#!/usr/bin/env bash
# ブランチを作成してチェックアウトし、Issue を着手状態にする。
# GraphQL が使えれば Issue に紐付けて作成し、403 の場合は git で作成する（紐付けは PR の Closes に任せる）。
# 使い方: start.sh <issue> <branch>
set -euo pipefail
issue=$1
branch=$2
if ! error=$(gh issue develop "$issue" --name "$branch" --checkout 2>&1); then
  if ! grep -q "HTTP 403" <<< "$error"; then
    echo "$error" >&2
    exit 1
  fi
  git checkout -B "$branch"
fi
"$(dirname "$0")/swap-label.sh" "$issue" status in-progress
