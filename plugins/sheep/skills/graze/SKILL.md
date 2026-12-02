---
name: graze
description: GitHub Issue を1件実装してプルリクエストを作成する。このリポジトリの特定の Issue への着手を頼まれたときに使う（例: "/sheep:graze 12"、"issue #12 を graze して"）。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[issue番号またはURL]"
---

# graze

- GitHub Issue を1件読み、実装して、プルリクエストを作成するスキル。
- 実装の進め方そのものは pstack に委譲し、このスキルは入口・出口・ガードレールだけを持つ。

## 引数

- issue（必須）: 現在のリポジトリの Issue 番号または URL。$ARGUMENTS で受け取る。
- issue が無い場合は、他のことをする前にまず聞く。

## 前提

- /sheep:sheep-common の「前提」に従う。

## 手順

1. 規約の把握
   - /sheep:sheep-common と /commons:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. Issue の確認
   - 次のコマンドで Issue を取得し、タイトルと本文をタスクとして扱う。

     ```
     gh issue view <issue>
     ```

   - その Issue を参照する open なプルリクエストが既にないか確認する。
   - 既にある場合は、重複して着手せず、その旨を報告して止まる。
3. ブランチ作成と着手
   - 次のスクリプトで、ブランチを Issue に紐付ける。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <issue> <branch>
     ```

4. 実装
   - Issue のタイトルと本文をタスクとして、sheep-common の「実装の委譲」に従う。
   - プルリクエストの作成と CI 対応は後続の手順で行う。
   - 作業を続けられない問題が見つかった場合は、sheep-common の「終了手順」に従って止まる。
5. 自己レビュー
   - sheep-common の「自己レビュー」に従う。
   - "act on" 以外で重要な指摘は、プルリクエスト本文に残して見えるようにする。
6. プルリクエスト作成
   - コミットは小さく、レビューしやすい単位に分ける。
   - プルリクエストを作成する。本文には、変更の概要と検証の証跡（実行したことと観測した結果）を書く。
   - 次のスクリプトで、プルリクエストの体裁を整える。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/prepare-pr.sh <issue> <pr>
     ```

7. CI 監視
   - sheep-common の「CI 監視」に従う。
   - その後に届いたコメントには反応しない（それは mend の仕事）。
8. レビュー待ちへの移行
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <pr>
     ```

## ガードレール

- 対象の Issue の範囲だけで作業する。
- sheep-common の「ガードレール」に従う。
- Issue を手で閉じない。
