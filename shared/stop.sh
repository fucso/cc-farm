#!/usr/bin/env bash
# 作業を止め、人間の判断待ちにして理由を Issue にコメントする。
# 使い方: stop.sh <skill> <issue> <理由>   例: stop.sh graze 12 "依存が見つかった"
set -euo pipefail
skill=$1
issue=$2
reason=$3
"$(dirname "$0")/swap-label.sh" "$issue" status needs-human
gh api -X POST "repos/{owner}/{repo}/issues/$issue/comments" \
  -f body="<!-- farm:$skill:needs-human -->"$'\n'"$reason" > /dev/null
