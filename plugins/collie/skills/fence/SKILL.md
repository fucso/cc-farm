---
name: fence
description: farm の運用に必要なラベルを、現在のリポジトリに登録する。farm を導入するリポジトリの初期設定を頼まれたときに使う（例: "/collie:fence"、"このリポジトリに farm のラベルを作って"）。
---

# fence

- farm の運用に必要なラベルを、現在のリポジトリに作成し、説明を定義に合わせるスキル。
- ラベルの登録後に、farm のラベルが無い既存の Issue を取り込む。

## 前提

- gh と jq が利用可能で、認証済みであること。

## 手順

1. 変更計画の作成
   - 次のスクリプトを実行し、出力をファイルに保存する。作成するラベル（create）と、名前と説明を更新するラベル（update）が JSON で出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/sync.sh
     ```

   - create と update がどちらも空の場合は、手順 2 を飛ばして手順 3 に進む。
2. 適用
   - 変更計画のファイルを渡して、次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/sync.sh --apply <plan-file>
     ```

   - 失敗した場合は、手順 1 からやり直す。
3. 既存の Issue の取り込み
   - 次のスクリプトで、farm のラベルが無い open な Issue の番号を取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/unmanaged.sh
     ```

   - 1件以上ある場合は、その番号のリストを引数に /collie:fold を呼び出す。
4. 報告
   - 適用した差分（作成・更新したラベル）を報告する。
