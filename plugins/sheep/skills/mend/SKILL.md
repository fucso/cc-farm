---
name: mend
description: changes requested のレビューコメントに対応して、PR を修正する。レビューコメントへの対応を頼まれたときに使う（例: "/sheep:mend 12"、"PR #12 のレビューに対応して"）。実装の進め方は pstack の poteto-mode に、自己レビューは interrogate に委譲する。マージはしない。
argument-hint: "[PR番号またはURL]"
---

# mend

- changes requested のレビューコメントに対応し、PR を更新するスキル。
- 実装そのものは pstack に委譲し、このスキルは入口・出口・ガードレールだけを持つ。
- 進め方は graze と対称にする。

## 引数

- pr（必須）: 現在のリポジトリの PR 番号または URL。$ARGUMENTS で受け取る。
- 対象の Issue は PR から特定する。
- pr が無い場合は、他のことをする前にまず聞く。

## 前提

- graze と同じ。
- sheep プラグインの graze スキルのスクリプトを共用する。

## 手順

1. 規約の把握
   - /commons:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 着手
   - 次のスクリプトで、PR のブランチをチェックアウトし、Issue を in-progress にする。Issue 番号が出力される。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/start.sh <pr>
     ```

3. 対象スレッドの取得
   - 次のスクリプトで、対応対象のスレッドを取得する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/threads.sh <pr>
     ```

   - 対象の定義
     - 未解決のスレッドだけが対象。
     - 最後のコメントが farm:mend の種別マーカー付きの返信で終わっているスレッドは対象外。
     - 最後のコメントがユーザーのスレッドは対象。farm の質問へのユーザーの返信も含む。
   - 対象が無い場合は、何もせず手順 8 に進む。
4. 実装
   - 対象スレッドのファイル、行、コメント本文からタスクを組み立てて /pstack:poteto-mode を起動する。
   - 完了条件として「実装と検証まで」を付け加える。push とコメント返信は後続の手順で行うため、poteto-mode 側では行わない。
   - playbook は指定しない。poteto-mode のルーターに選ばせる。
   - この環境で実検証が不可能な場合は、証跡を偽らず、その旨をコメントの返信に明記する。
   - 作業を続けられない問題が見つかった場合は、「終了手順」に従って止まる。
5. 自己レビュー
   - 差分に対して /pstack:interrogate を実行する。
   - "act on" に分類された指摘は直す。
6. push と返信
   - コミットは小さく、レビューしやすい単位に分けて push する。
   - 対応した各スレッドに、次のスクリプトで返信する。スレッドは resolve しない。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/reply.sh <pr> <commentId> <fixed|not-fixed|question> <本文>
     ```

   - 種別
     - fixed: 修正して対応した。対応内容を書く。
     - not-fixed: 修正しなかった。理由を書く。
     - question: 対応方針についてユーザーへの質問。
7. CI 監視
   - PR のチェックを監視し、自分の変更が原因の失敗は直す。
   - 無関係な失敗や環境起因の失敗は、追いかけずに報告する。
   - CI がグリーンになったら監視を終える。
8. 終わり方
   - question の返信が1つもない場合は、次のスクリプトを実行する。Issue が in-review に戻り、再レビュー依頼が出る。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/finish.sh <issue> <pr>
     ```

   - question の返信がある場合は、次のスクリプトを実行する。Issue が needs-human になり、再レビュー依頼は出ない。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/hold.sh <issue>
     ```

## 終了手順

- 隠れた依存が見つかるなど、作業を続けられない場合の止まり方。
- 次のスクリプトを、理由を添えて実行して終了する。

  ```
  ${CLAUDE_SKILL_DIR}/scripts/stop.sh <issue> <理由>
  ```

## ガードレール

- 対象の PR の範囲だけで作業する。
- マージはしない。スレッドを resolve しない。
