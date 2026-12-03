#!/usr/bin/env bash
# ブランチを作って Issue に紐付け、着手状態にする。
# 使い方: start.sh <issue> <branch>
set -euo pipefail
issue=$1
branch=$2
gh issue develop "$issue" --name "$branch" --checkout
"$(dirname "$0")/swap-label.sh" "$issue" status in-progress
