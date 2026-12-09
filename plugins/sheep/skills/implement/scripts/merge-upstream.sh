#!/usr/bin/env bash
# 指定したブランチを、現在のブランチに順に取り込む。
# 成功した場合は {"status":"merged"} を出力する。
# コンフリクトした場合は、作業ツリーにそのまま残し、{"status":"conflict","branch":"...","files":[...]} を出力して非ゼロで終了する。
# 使い方: merge-upstream.sh <branch>...
set -euo pipefail
git fetch origin >&2
for branch in "$@"; do
  if ! git merge --no-edit "origin/$branch" >&2; then
    files=$(git diff --name-only --diff-filter=U)
    if [ -z "$files" ]; then
      echo "merge が失敗した: $branch" >&2
      exit 1
    fi
    jq -n --arg branch "$branch" --arg files "$files" '{status: "conflict", branch: $branch, files: ($files | split("\n"))}'
    exit 1
  fi
done
echo '{"status":"merged"}'
