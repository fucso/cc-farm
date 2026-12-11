#!/usr/bin/env bash
# 提案コメントを構想 Issue に書き、Issue を提案済みにする。マーカーはこのスクリプトが先頭に付ける。
# 使い方: finish.sh <issue> <body-file>
set -euo pipefail
issue=$1
body_file=$2
gh api -X POST "repos/{owner}/{repo}/issues/$issue/comments" \
  -f body="<!-- farm:sheep-survey:proposal -->"$'\n'"$(cat "$body_file")" > /dev/null
"$(dirname "$0")/swap-label.sh" "$issue" status proposed
