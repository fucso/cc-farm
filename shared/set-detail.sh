#!/usr/bin/env bash
# Issue の詳細度ラベルを付け替える。ステータスが無ければ、ready のときは farm:status:ready を、それ以外のときは farm:status:needs-investigation も付ける。
# 使い方: set-detail.sh <issue> <idea|draft|ready>
set -euo pipefail
issue=$1
level=$2
"$(dirname "$0")/swap-label.sh" "$issue" detail "$level"
if ! gh api "repos/{owner}/{repo}/issues/$issue/labels" --paginate --jq '.[].name' | grep -q '^farm:status:'; then
  if [ "$level" = "ready" ]; then
    "$(dirname "$0")/swap-label.sh" "$issue" status ready
  else
    "$(dirname "$0")/swap-label.sh" "$issue" status needs-investigation
  fi
fi
