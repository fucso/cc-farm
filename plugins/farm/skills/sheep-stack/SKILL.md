---
name: sheep-stack
description: 構想 Issue のタスクの PR が出揃っていれば、それらを GitHub の Stack にまとめる。Issue を in-review にした直後に使う。対象外や PR が揃っていない場合は、何も変更せずに終了する。
argument-hint: "[issue番号]"
---

# stack

- 構想 Issue（farm:kind:concept）のタスクの PR を、依存順に並んだ1つの Stack にまとめるスキル。
- 下の PR の取り込みは、コンフリクトの解消まで、このスキルの中で終える。

## 引数

- issue（必須）: in-review にしたばかりのタスクの Issue 番号。$ARGUMENTS で受け取る。
- issue が無い、または不正な場合は、聞かずに終了する。

## 手順

1. 規約の把握
   - /farm:common-sense を呼び出し、farm の規約と状態の流れを把握する。
2. 計画
   - 次のスクリプトを実行し、標準出力を計画ファイルに保存する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-plan.sh <issue>

     return { status: create | append | blocked | skip, reason, stack: [{ issue, pr, branch, base }]（下から順）, stackNumber, add: [PR番号] }
     ```

   - 終了コードが 10 の場合は、何も変更せずに終了する。status が blocked の場合は、reason を最後のメッセージで報告する。
   - 終了コードが 0 の場合は、手順 3 に進む。
3. 取り込み中の保護
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-lock.sh lock <計画ファイル>
     ```

   - 終了コードが 10 の場合は、ほかの実行が取り込み中なので、何も変更せずに終了する。

4. 取り込み
   - 現在のブランチ名を控え、次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-integrate.sh <計画ファイル>

     return { status: "merged", changed: [更新したブランチ] } または { status: "conflict", branch, issue, files }（conflict の場合は終了コード 11）
     ```

   - conflict の場合は、files のコンフリクトを解消してコミットし、スクリプトを再実行する。
   - 解消に人間の判断が要る場合は、手順 E1 に進む。
5. 確認
   - コンフリクトを解消したブランチは、ビルドとテストで確かめる。
   - 確かめられない場合や、失敗が解消できない場合は、手順 E1 に進む。
6. Stack の作成
   - 取り込みがすべて終わってから、次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-publish.sh <計画ファイル>
     ```

   - スクリプトが失敗した場合は、手順 E2 に進む。
7. PR 本文の更新
   - stack の各 PR の本文のうち、base について書いてある行を、Stack での位置と新しい base に合わせる。
8. 後始末
   - 次のスクリプトを実行する。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-lock.sh unlock <計画ファイル>
     ```

   - 手順 6 で push したブランチの CI を監視する。
     - 取り込みが原因の失敗は、直して push する。
     - 無関係な失敗は、直さずに最後のメッセージで報告する。
   - 最後のメッセージで、作成した（または足した）Stack の PR を下から順に報告する。

## 例外の手順

- E1: 人間の判断が要るコンフリクト
  1. 次のスクリプトを実行し、push も base の付け替えもせずに取り込みを破棄する。<戻り先ブランチ>は手順 4 で控えたブランチ。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-integrate.sh <計画ファイル> --abort <戻り先ブランチ>
     ```

  2. 次のスクリプトを実行し、コンフリクトした PR の Issue 以外を in-review に戻す。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-lock.sh unlock <計画ファイル> --except <コンフリクトした Issue>
     ```

  3. 次のスクリプトを実行し、コンフリクトした PR の Issue を needs-human にする。理由に、コンフリクトしたファイルと、人間が判断すべきことを書く。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stop.sh stack <コンフリクトした Issue> <理由>
     ```

  4. そこで終了する。
- E2: Stack を作れなかった
  1. 次のスクリプトを実行し、全 Issue を in-review に戻す。

     ```
     ${CLAUDE_SKILL_DIR}/scripts/stack-lock.sh unlock <計画ファイル>
     ```

  2. 失敗の原因を最後のメッセージで報告して終了する。Issue のラベルは in-review のままにする。

## ガードレール

- 構想 Issue の sub-issue のタスクの PR だけを対象にする。
- 取り込みがすべて終わるまで、push と base の付け替えをしない。
- rebase と force-push は使わない。
- マージはしない。
