#!/usr/bin/env bash
# PR を ready for review にし、Issue をレビュー待ちにする。
# 使い方: finish.sh <issue> <pr>
set -euo pipefail
issue=$1
pr=$2
gh pr ready "$pr"
"$(dirname "$0")/swap-label.sh" "$issue" status in-review
