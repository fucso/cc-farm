---
name: collie-patrol
description: 全 open Issue の状態を詳細度とステータスで集計し、調査待ちの Issue に調査を dispatch する。単発実行で、必要な処理を済ませて終了する。Issue 全体の状態確認や調査の dispatch を頼まれたときに使う（例: "/farm:collie-patrol"、"patrol して"）。
---

# patrol

- 全 open Issue の状態を1回確認し、調査待ちの Issue に調査（sniff または survey）を dispatch して終了するスキル。

## 前提

- farm プラグインがインストールされていて、/farm:common-sense が使えること。
- gh と jq が利用可能で、認証済みであること。
- claude の `--cloud` オプションと、疑似端末を割り当てる script コマンドが使えること。
- farm:status: のラベルがリポジトリに存在すること。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 確認と実行
   - 次のスクリプトを実行する。結果は JSON で出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/run.sh

     return { counts: [{ detail, status, count }], dispatched: [{ issue, url }], failed: [{ issue, error }], stuckInvestigating: [{ issue, since }], awaitingMuster: [Issue番号] }
     ```

3. 報告
   - 結果を shepherd に報告する。
     - counts: 詳細度とステータスごとの件数（dispatch 前の集計）
     - dispatched: 調査を dispatch したもの（セッションの URL を含む）
     - failed: dispatch に失敗したもの（原因を含む）
     - stuckInvestigating: 閾値（thresholds.json）を超えて調査中のまま止まっているもの
     - awaitingMuster: 提案済みで、muster 待ちのもの
   - 該当が無い項目は「なし」と書く。

## フロー

```mermaid
flowchart TD
    A[全 open Issue を取得] --> B[詳細度とステータスで集計]
    A --> C{ステータス}
    C -->|needs-investigation| G{farm:kind:concept}
    G -->|あり| H[survey を dispatch して investigating に付け替え]
    G -->|なし| D[sniff を dispatch して investigating に付け替え]
    C -->|investigating| E{閾値を超えて変化なし}
    E -->|はい| F[報告対象]
    C -->|proposed| F
```
