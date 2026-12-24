---
name: sheep-trail
description: PR のブランチに main を取り込み、コンフリクトの解消と CI のパスまで進める。他の PR のマージで behind になった PR の追従を頼まれたときに使う（例: "/farm:sheep-trail 12"、"PR #12 に main を取り込んで"）。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[PR番号またはURL]"
---

# trail

- PR のブランチに main を取り込み、PR を main に追従させるスキル。
- 実装から CI 監視までは /farm:sheep-implement に委譲する。

## 引数

- pr（必須）: 現在のリポジトリの PR 番号または URL。$ARGUMENTS で受け取る。
- pr が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 着手
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <pr>

     return { issue: Issue 番号, base: PR のマージ先 }
     ```

   - 終了コードが 10 の場合は、止まっているので、そこで終了する。
   - 終了コードが 0 の場合は、手順 3 に進む。

3. 実装
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/context.sh <issue>

     return { issue: { number, title, body }, dependencies: [{ issue: { number, title, body }, pr: { number, branch, title, body } }] }
     ```

   - 次のタスクと context.sh の出力を合わせて、タスクを組み立てる。
     - コンフリクトの解消と、マージされた変更への追従（ビルドや CI の失敗の修正）だけを行う。
     - 変更の範囲は、base を取り込むために必要なものだけにする。
     - レビューコメントへの対応はしない。
   - 次の形式で /farm:sheep-implement を呼び出す。

     ```
     /farm:sheep-implement --pr <pr> --base <base> <タスク>
     ```

   - 結果が success の場合は、手順 4 に進む。
   - 結果が stopped の場合、または追従の範囲を超える変更が必要な場合は、次のスクリプトを実行して終了する。理由を書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stop.sh trail <issue> <理由>
     ```

4. 終わり方
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue>
     ```
5. Stack への取り込み
   - /farm:sheep-stack を呼び出す。

     ```
     /farm:sheep-stack <issue>
     ```

## ガードレール

- 対象の PR の範囲だけで作業する。
- マージはしない。
