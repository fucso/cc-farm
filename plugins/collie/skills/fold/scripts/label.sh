#!/usr/bin/env bash
# Issue に詳細度とステータスのラベルを付ける。ステータスが none のときは、ステータスのラベルに触れない。
# 使い方: label.sh <issue> <idea|draft|ready> <ready|in-review|none>
set -euo pipefail
dir=$(dirname "$0")
"$dir/swap-label.sh" "$1" detail "$2"
if [ "$3" != "none" ]; then
  "$dir/swap-label.sh" "$1" status "$3"
fi
