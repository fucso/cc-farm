#!/usr/bin/env bash
# 提案コメントを Issue に書き、Issue を提案済みにする。マーカーはこのスクリプトが先頭に付ける。
# 使い方: finish-proposal.sh <skill> <issue> <body-file>
set -euo pipefail
skill=$1
issue=$2
body_file=$3
gh api -X POST "repos/{owner}/{repo}/issues/$issue/comments" \
  -f body="<!-- farm:$skill:proposal -->"$'\n'"$(cat "$body_file")" > /dev/null
"$(dirname "$0")/swap-label.sh" "$issue" status proposed
