---
name: roundup
description: GitHub の状態を見て、graze と mend の dispatch とラベルの付け替えを行う。単発実行で、必要な処理を済ませて終了する。dispatch の実行を頼まれたときに使う（例: "/collie:roundup"、"roundup して"）。
argument-hint: ""
---

# roundup

- GitHub の状態を1回スキャンし、必要な dispatch とラベルの付け替えを行って終了するスキル。
- 常駐しない。何度実行しても同じ状態に収束する。

## 前提

- commons プラグインがインストールされていて、/commons:common-sense が使えること。
- gh と jq が利用可能で、認証済みであること。
- claude の `--cloud` オプションが使えること。
- farm:status: のラベルがリポジトリに存在すること。

## 引数

- なし。

## 手順

1. 規約の把握
   - /commons:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. スキャンと実行
   - 次のスクリプトを実行する。結果は JSON で出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/run.sh
     ```

3. 報告
   - 結果を shepherd に報告する。
     - dispatched: dispatch したもの
     - relabeled: ラベルを付け替えたもの
     - stalledInProgress: 閾値（thresholds.json）を超えて止まっている in-progress
     - needsHuman: 人間の判断待ちのもの
   - 該当が無い項目は「なし」と書く。

## フロー

```mermaid
flowchart TD
    A[farm:status: ごとに Issue を取得] --> B{ステータス}
    B -->|ready| C{open な blocker}
    C -->|あり| D[blocked に付け替え]
    C -->|なし| E[graze を dispatch]
    B -->|blocked| F{blocker がすべて closed}
    F -->|はい| G[ready に付け替え]
    B -->|in-review| H{mend の対象スレッドが1件以上}
    H -->|はい| I[mend を dispatch]
    B -->|in-progress| J{閾値を超えて変化なし}
    J -->|はい| K[報告対象]
    B -->|needs-human| K
```

## ガードレール

- dispatch の記録を Issue にコメントしない。
- in-progress と needs-human の Issue は dispatch しない。
