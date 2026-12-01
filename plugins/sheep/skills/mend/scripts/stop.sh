#!/usr/bin/env bash
# 作業を止め、人間の判断待ちにして理由を Issue にコメントする。
# 使い方: stop.sh <issue> <理由>
set -euo pipefail
dir=$(dirname "$0")
issue=$1
reason=$2
"$dir/../../graze/scripts/set-status.sh" "$issue" needs-human
gh issue comment "$issue" --body "<!-- farm:mend:needs-human -->"$'\n'"$reason"
