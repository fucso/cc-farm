---
name: collie-fence
description: farm の運用に必要なラベルを、現在のリポジトリに登録する。farm を導入するリポジトリの初期設定を頼まれたときに使う（例: "/farm:collie-fence"、"このリポジトリに farm のラベルを作って"）。
---

# fence

- farm の運用に必要なラベルを、現在のリポジトリに登録するスキル。
- ラベルの登録後に、既存の Issue を取り込む。

## 前提

- gh と jq が利用可能で、認証済みであること。

## 手順

1. ラベルの登録
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/sync.sh

     return { create: [作成したラベル], update: [更新したラベル] }
     ```

2. 既存の Issue の取り込み
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/unmanaged.sh

     return 取り込み対象の Issue 番号（1行に1件）
     ```

   - 各番号について、その番号を引数に /farm:collie-fold を1件ずつ呼び出す。
3. 報告
   - 適用した差分（作成・更新したラベル）を報告する。
