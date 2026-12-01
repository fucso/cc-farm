#!/usr/bin/env bash
# question の返信があるときの終わり方。Issue を人間の判断待ちにし、再レビュー依頼は出さない。
# 使い方: hold.sh <issue>
set -euo pipefail
dir=$(dirname "$0")
"$dir/../../graze/scripts/set-status.sh" "$1" needs-human
