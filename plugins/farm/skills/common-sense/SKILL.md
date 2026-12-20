---
name: common-sense
description: farm の共有規約（状態モデル、状態遷移、依存、Issue の設計への参照、コメント規約、PR 規約、経緯の置き場所）を定義する。Issue のラベル・コメント・PR を扱う前に参照する。定義のみで、実行はしない。
user-invocable: false
---

# common-sense

- farm の各スキルが共通で参照する規約の定義。
- このスキル自身は何も実行しない。規約を読んで、呼び出し元のスキルが従う。

## 状態モデル

- ステータスのラベルは farm:status: prefix を持つ。Issue にのみ付け、PR には付けない。
- ステータスのラベルは常に1つまで。遷移時は新しいラベルを付けて古いラベルを外す（付け替え）。
  - 付け替えの対象は farm:status: prefix のラベルだけ。farm:detail: ラベルには触れない。
- ラベルの種類と意味は、labels.json に定義している。
- done はラベルを持たない。Issue が closed（completed）であることから導出する。

## 状態遷移

```mermaid
stateDiagram-v2
    state "farm:status:ready" as ready
    state "farm:status:in-progress" as in_progress
    state "farm:status:in-review" as in_review
    state "farm:status:needs-human" as needs_human
    state "farm:status:blocked" as blocked
    state "farm:status:needs-investigation" as needs_investigation
    state "farm:status:investigating" as investigating
    state "farm:status:proposed" as proposed
    [*] --> ready: muster が起票、または fold が取り込み
    [*] --> in_review: fold が open な PR を持つ Issue を取り込み
    ready --> in_progress: graze が着手
    in_progress --> in_review: graze / mend が終了
    in_progress --> needs_human: 人間の判断が要る問題を検出
    in_review --> in_progress: changes requested を roundup が検出し、mend が着手
    in_review --> in_progress: behind を roundup が検出し、trail が着手
    in_progress --> in_review: trail が終了
    in_review --> [*]: マージして closed（completed）= done
    ready --> blocked: closed でも in-review でもない blocker がある
    blocked --> in_progress: blocker がすべて closed または in-review になり、graze が着手
    [*] --> needs_investigation: ユーザーが調査を依頼、または muster が ready 以外で起票
    needs_investigation --> investigating: sniff が着手
    investigating --> proposed: sniff が提案を投稿して終了
    needs_human --> in_review: 人間が応答し、open な PR がある
    needs_human --> ready: 人間が応答し、open な PR がない
    proposed --> investigating: ユーザーの最新コメントを patrol が検出し、sniff が着手
    proposed --> ready: shepherd のリアクションまたは同意を検出し、adopt が方針提案を採用して本文に反映
    investigating --> needs_human: 人間の判断が要る問題を検出
```

- ready に遷移するのは muster と fold と adopt だけ。
- muster は、ready 以外の詳細度で起票した Issue に、needs-investigation を付ける。
- fold は、詳細度が ready の Issue を ready に、open な PR を持つ Issue を in-review にする。それ以外の Issue にはステータスを付けない。
- needs-human への遷移では、理由をコメントに書く。
- changes requested は、in-review の Issue で mend の対象スレッドが1件以上あることから、roundup が検出する。
- behind は、in-review の Issue の PR のブランチが base より遅れていることから、roundup が検出する。ただし mend の対象スレッドがある場合は、mend を先に dispatch する。
- 人間の応答は、roundup が構造上の条件から検出し、止まる前のステータス（open な PR があれば in-review、なければ ready）に戻す。調査系の needs-human は対象外。
- in-progress の Issue は、ユーザーが触らない。
- 調査系（needs-investigation / investigating / proposed）は、実装系と並行する。
  - needs-investigation は、sniff の dispatch 待ちであり、ユーザーが調査を依頼する印でもある。
  - ラベルのない draft は、調査の対象にしない。
  - investigating の Issue は、ユーザーが触らない。
  - proposed の Issue は、最新コメントがエージェント以外なら sniff（構想 Issue は survey）で再調査し、最新の方針提案に shepherd の +1 リアクションがあれば adopt で ready にする。
  - コメントの意味（同意か変更か）は、キーワード照合ではなくエージェントが判定する。
  - 「やらないほうがよい」という結論も、提案として出し、proposed にする。

## 構想 Issue

- 構想・マイルストーンの Issue は、種別ラベル farm:kind:concept で、タスク Issue と分ける。
  - 種別ラベルの定義は labels.json [farm:kind:] にある。
- 構想 Issue は、複数のタスクにまたがり、閉じない。
- farm:detail: ラベルは付けない。ready にする対象ではないため。
- ステータスのライフサイクルは、調査系（needs-investigation / investigating / proposed）と共通。
- 調査の dispatch 先は、構想 Issue なら survey、それ以外は sniff。

## Issue と PR の紐付け

- ブランチは、可能であれば Issue に紐付けて作成する。
- ブランチを Issue に紐付けられない環境では、PR 本文の Closes による紐付けで足りる。

## 依存

- GitHub のネイティブな依存関係（blocked by）を正本とする。
- Issue 本文には、依存を書かない。
- blocked は、closed でも in-review でもない blocker の有無から導出する。
- 導出した結果に合わせて、blocked ラベルを同期する。

## Issue の設計

- Issue の設計は issue-design を参照する。

## コメント規約

- コメントは、ラベルで表現できない事態のときだけ書く。
- 書き先は問題の種類で決める。
  - 要件の問題は、Issue に書く。
  - 実装の問題は、PR に書く。
- エージェントが書くコメントの先頭には、farm のコメントであることが分かるマーカーを入れる。
  - マーカーの形式は、次の HTML コメント。<スキル>は書いたスキル名、<種別>はコメントの種類。

    ```
    <!-- farm:<スキル>:<種別> -->
    ```

  - 種別は、書いたスキルが定める。
    - スキルごとの種別の一覧は、そのスキルの comment-prefix.json に定義している。

## 経緯の置き場所

- コード（コメントを含む）に、経緯や以前の実装の打ち消しを書かない。
- コードは現在の仕様だけを表す。
- 経緯と判断の記録は Issue に置き、Issue を ADR として扱う。
- 経緯をたどるときは、git の変更履歴から PR と Issue をたどる。
