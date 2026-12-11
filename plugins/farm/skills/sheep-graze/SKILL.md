---
name: sheep-graze
description: GitHub Issue を1件実装してプルリクエストを作成する。このリポジトリの特定の Issue への着手を頼まれたときに使う（例: "/farm:sheep-graze 12"、"issue #12 を graze して"）。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[issue番号またはURL]"
---

# graze

- GitHub Issue を1件読み、実装して、プルリクエストを作成するスキル。
- 実装から CI 監視までは /farm:sheep-implement に委譲し、このスキルは入口・出口・ガードレールだけを持つ。

## 引数

- issue（必須）: 現在のリポジトリの Issue 番号または URL。$ARGUMENTS で受け取る。
- issue が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. Issue の確認
   - 次のコマンドで Issue を取得し、タイトルと本文をタスクとして扱う。

     ```
     gh api repos/{owner}/{repo}/issues/<issue>
     ```

   - その Issue を参照する open なプルリクエストが既にないか確認する。
   - 既にある場合は、重複して着手せず、その旨を報告して止まる。
3. ブランチ作成と着手
   - 次のスクリプトで、ブランチを作成してチェックアウトし、Issue を in-progress にし、PR のマージ先と依存先の PR を決める。
   - ブランチを Issue に紐付けられない環境では、紐付けは PR の Closes に任せる。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <issue> <branch>

     return { base: PRのマージ先, dependencies: [{ issue, pr, branch, base }]（open な依存先の PR） }
     ```

4. 実装
   - 次のスクリプトで、Issue と依存先の内容を JSON にまとめる。これをタスクとして渡す。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/context.sh <issue>

     return { issue: { number, title, body }, dependencies: [{ issue: { number, title, body }, pr: { number, branch, title, body } }] }
     ```

   - 次の形式で /farm:sheep-implement を呼び出す。

     ```
     /farm:sheep-implement --base <base> --upstream <dependencies の各ブランチ> <context.sh の出力>
     ```

   - 結果が success の場合は、手順 5 に進む。
   - 結果が stopped の場合は、次のコマンドで止まって終了する。reason と detail を理由に書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stop.sh graze <issue> <理由>
     ```

5. プルリクエストの体裁
   - 結果の pr に対して、次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/prepare-pr.sh <issue> <pr>
     ```

6. レビュー待ちへの移行
   - その後に届いたコメントには反応しない（それは mend の仕事）。
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <pr>
     ```

## ガードレール

- 対象の Issue の範囲だけで作業する。
- マージはしない。
- Issue を手で閉じない。
