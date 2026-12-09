#!/usr/bin/env bash
# 指定したブランチを、現在のブランチに順に取り込む。コンフリクトはそのまま作業ツリーに残して非ゼロで終了する。
# 使い方: merge-upstream.sh <branch>...
set -euo pipefail
git fetch origin
for branch in "$@"; do
  git merge --no-edit "origin/$branch"
done
