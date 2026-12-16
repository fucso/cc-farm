#!/usr/bin/env bash
# 指定のスキルを Issue 番号つきで実行するクラウドセッションを dispatch し、セッションの URL を標準出力に返す。
# 失敗の場合は、原因を標準エラーに出して、終了コード 1 で終わる。
# 使い方: dispatch-skill.sh <skill> <issue>
set -euo pipefail
skill=$1
issue=$2
repo=$(gh api repos/{owner}/{repo} --jq .full_name)
prompt="AGENTS.md を読み、そのルールに従うこと。次のコマンドでプラグインをインストールすること。
claude plugin marketplace add michael-denyer/pstack-claude
claude plugin marketplace add $repo
claude plugin install farm@cc-farm
その後、/farm:$skill $issue を実行すること。
スキルを起動できなかった場合は、plugins/farm/skills/$skill/SKILL.md を辿り、その手順を最後まで実行すること。"
exec "$(dirname "$0")/dispatch.sh" "$prompt"
