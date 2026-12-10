#!/usr/bin/env bash
# Issue をレビュー待ちに戻す。
# 使い方: finish.sh <issue>
set -euo pipefail
"$(dirname "$0")/swap-label.sh" "$1" status in-review
