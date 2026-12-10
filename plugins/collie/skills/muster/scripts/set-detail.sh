#!/usr/bin/env bash
# Issue の詳細度ラベルを付け替える。ready のときは、ステータスが無ければ farm:status:ready も付ける。
# 使い方: set-detail.sh <issue> <idea|draft|ready>
set -euo pipefail
issue=$1
level=$2
"$(dirname "$0")/swap-label.sh" "$issue" detail "$level"
if [ "$level" = "ready" ] && ! gh api "repos/{owner}/{repo}/issues/$issue/labels" --paginate --jq '.[].name' | grep -q '^farm:status:'; then
  "$(dirname "$0")/swap-label.sh" "$issue" status ready
fi
