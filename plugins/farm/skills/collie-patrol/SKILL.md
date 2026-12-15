---
name: collie-patrol
description: 全 open Issue の状態を詳細度とステータスで集計し、調査待ちの Issue に調査を dispatch する。単発実行で、必要な処理を済ませて終了する。Issue 全体の状態確認や調査の dispatch を頼まれたときに使う（例: "/farm:collie-patrol"、"patrol して"）。
---

# patrol

- 全 open Issue の状態を1回確認し、調査待ちの Issue に調査（sniff または survey）を dispatch し、承認された方針提案を反映して終了するスキル。

## 前提

- farm プラグインがインストールされていて、/farm:common-sense が使えること。
- gh と jq が利用可能で、認証済みであること。
- claude の `--cloud` オプションと、疑似端末を割り当てる script コマンドが使えること。
- farm:status: のラベルがリポジトリに存在すること。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 確認と実行
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/run.sh

     return { counts: [{ detail, status, count }], dispatched: [{ issue, url }], failed: [{ issue, error }], stuckInvestigating: [{ issue, since }], accepted: [Issue番号], acceptFailed: [{ issue, error }], awaitingMuster: [Issue番号] }
     ```

3. 報告
   - 結果をユーザーに報告する。
     - counts: 詳細度とステータスごとの件数（dispatch 前の集計）
     - dispatched: 調査を dispatch したもの（セッションの URL を含む）
     - failed: dispatch に失敗したもの（原因を含む）
     - stuckInvestigating: 閾値（thresholds.json）を超えて調査中のまま止まっているもの
     - accepted: shepherd の承認により、方針提案を本文に反映して ready にしたもの
     - acceptFailed: 承認の反映に失敗したもの（原因を含む）
     - awaitingMuster: 提案済みで、muster 待ちのもの
   - 該当が無い項目は「なし」と書く。
