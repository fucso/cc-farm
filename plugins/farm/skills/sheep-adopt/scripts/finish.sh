#!/usr/bin/env bash
# Issue の本文を更新して変更履歴をコメントに残し、詳細度とステータスを ready にする。
# 使い方: finish.sh <issue> <body-file> <history-file>
set -euo pipefail
issue=$1
body_file=$2
history_file=$3
dir=$(dirname "$0")
"$dir/update.sh" "$issue" "$body_file" "$history_file"
"$dir/set-detail.sh" "$issue" ready
"$dir/swap-label.sh" "$issue" status ready
