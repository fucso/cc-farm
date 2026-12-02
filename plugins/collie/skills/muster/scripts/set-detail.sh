#!/usr/bin/env bash
# Issue の詳細度ラベルを付け替える。ready のときは、ステータスが無ければ farm:status:ready も付ける。
# 使い方: set-detail.sh <issue> <idea|draft|ready>
set -euo pipefail
issue=$1
level=$2
farm-swap-label "$issue" detail "$level"
if [ "$level" = "ready" ] && ! gh issue view "$issue" --json labels --jq '.labels[].name' | grep -q '^farm:status:'; then
  farm-swap-label "$issue" status ready
fi
