---
name: fence
description: farm の運用に必要なラベルを、現在のリポジトリに登録する。farm を導入するリポジトリの初期設定を頼まれたときに使う（例: "/collie:fence"、"このリポジトリに farm のラベルを作って"）。
---

# fence

- farm の運用に必要なラベルを、現在のリポジトリに作成し、説明を定義に合わせるスキル。

## 前提

- gh と jq が利用可能で、認証済みであること。

## 手順

1. 変更計画の作成
   - 次のスクリプトを実行する。作成するラベル（create）と、説明を更新するラベル（update）が JSON で出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/sync.sh
     ```

   - create と update がどちらも空の場合は、変更なしと報告して終了する。
2. 確認
   - 変更計画を shepherd に提示し、適用してよいか確認する。
   - 承認されなかった場合は、何も変えずに終了する。
3. 適用
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/sync.sh --apply
     ```

4. 報告
   - 適用した変更を shepherd に報告する。
