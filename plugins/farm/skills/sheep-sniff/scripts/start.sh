#!/usr/bin/env bash
# Issue を調査中にする。
# 使い方: start.sh <issue>
set -euo pipefail
"$(dirname "$0")/swap-label.sh" "$1" status investigating
