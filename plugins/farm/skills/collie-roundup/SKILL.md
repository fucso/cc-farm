---
name: collie-roundup
description: GitHub の状態を見て、graze、mend、trail の dispatch とラベルの付け替えを行う。単発実行で、必要な処理を済ませて終了する。dispatch の実行を頼まれたときに使う（例: "/farm:collie-roundup"、"roundup して"）。
---

# roundup

- GitHub の状態を1回スキャンし、必要な dispatch とラベルの付け替えを行って終了するスキル。

## 前提

- farm プラグインがインストールされていて、/farm:common-sense が使えること。
- gh と jq が利用可能で、認証済みであること。
- claude の `--cloud` オプションと、疑似端末を割り当てる script コマンドが使えること。
- farm:status: のラベルがリポジトリに存在すること。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. スキャンと実行
   - 次のスクリプトを実行する。結果は JSON で出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/run.sh
     ```

3. 報告
   - 結果を shepherd に報告する。
     - dispatched: dispatch したもの（セッションの URL を含む）
     - failed: dispatch に失敗したもの（原因を含む）
     - relabeled: ラベルを付け替えたもの
     - stalledInProgress: 閾値（thresholds.json）を超えて止まっている in-progress
     - needsHuman: 人間の判断待ちのもの
   - 該当が無い項目は「なし」と書く。

## フロー

```mermaid
flowchart TD
    A[farm:status: ごとに Issue を取得] --> B{ステータス}
    B -->|ready| C{closed でも in-review でもない blocker}
    C -->|あり| D[blocked に付け替え]
    C -->|なし| E[graze を dispatch]
    B -->|blocked| F{blocker がすべて closed または in-review}
    F -->|はい| G[graze を dispatch]
    B -->|in-review| H{mend の対象スレッドが1件以上}
    H -->|はい| I[mend を dispatch]
    H -->|いいえ| L{ブランチが base より behind}
    L -->|はい| M[trail を dispatch]
    B -->|in-progress| J{閾値を超えて変化なし}
    J -->|はい| K[報告対象]
    B -->|needs-human| K
```
