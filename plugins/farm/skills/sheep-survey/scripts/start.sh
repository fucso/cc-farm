#!/usr/bin/env bash
# 構想 Issue を調査中にする。
# 使い方: start.sh <issue>
set -euo pipefail
"$(dirname "$0")/swap-label.sh" "$1" status investigating
