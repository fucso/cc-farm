# 🐑 cc-farm

- collie 🐕（牧羊犬）が sheep 🐑（羊）の群れを管理する牧場、という世界観の Claude Code プラグイン集。
- GitHub Issue でタスクを管理し、マネージャーとワーカーで開発を回すための marketplace。
- タスクは GitHub Issue に置き、ワーカー（sheep 🐑）が1頭につき1件の Issue をプルリクエストに変える。
- 全体設計は [issue #1](https://github.com/fucso/cc-farm/issues/1) にある。

## インストール

```
/plugin marketplace add fucso/cc-farm
/plugin marketplace add michael-denyer/pstack-claude
/plugin install farm@cc-farm
```

- farm は、ワーカー（sheep 🐑）、マネージャー（collie 🐕）、共有規約（commons 🌾）の3つの役割を1つのプラグインにまとめている。
- 役割の区別はスキル名で表す。
  - ワーカー用: `farm:sheep-<skill>`
  - マネージャー用: `farm:collie-<skill>`
  - 共有規約: `farm:<skill>`
- farm は pstack（poteto-mode）に依存している。plugin.json の dependencies で宣言しているため、farm のインストール時に自動でインストールされる。
- 自動インストールには、依存先の marketplace を先に追加しておくことと、cc-farm 側の marketplace.json で allowCrossMarketplaceDependenciesOn に pstack-claude を許可していることが必要。

## 使い方

```
/farm:collie-muster <テーマまたはissue番号>
```

- collie 🐕 が、エージェントと対話して Issue を起票・更新する。
- 最後に詳細度（farm:detail:idea / draft / ready）を評価し、ラベルを付け替える。
- ready のときは farm:status:ready も付く。

```
/farm:sheep-graze <issue番号>
```

- Issue を読み、poteto-mode で実装し、interrogate で自己レビューし、ドラフトのプルリクエストを作成し、CI を見て、レビュー待ち（farm:status:in-review）にする。
- 規約は 共有規約 🌾 の common-sense スキルが、Issue の設計規約は issue-design スキルが定義している。
- マージはしない。それは shepherd 🧑‍🌾（羊飼い）の仕事である。

### fence 🐕

```
/farm:collie-fence
```

- farm を導入するリポジトリ（field 🌱）に、farm の運用に必要なラベル（farm:status:、farm:detail:、farm:kind:）を登録する。
- 作成・更新するラベルを、確認を待たずに適用し、適用した差分を shepherd 🧑‍🌾 に報告する。
- 既にあるラベルは、名前の大文字小文字と説明を定義に合わせる。何度実行しても同じ状態に収束する。

### fold 🐕

```
/farm:collie-fold <issue番号>
```

- farm 外で起票された既存の Issue を1件、farm の管理下に取り込む。
- 提案（詳細度、ステータス、作り直すかどうか、紐付いている open な PR）を提示し、shepherd 🧑‍🌾 の回答に従ってラベル付けと作り直しを行う。取り込まないという回答もできる。
- 作り直した場合、元の Issue は closed（not planned）になり、作り直した Issue へのリンクが残る。
- fence 🐕 は、ラベルの登録後に、farm のラベルが無い open な Issue を1件ずつ fold に渡す。

### roundup 🐕

```
/farm:collie-roundup
```

- GitHub の状態を1回スキャンし、graze、mend、trail の dispatch、ready から blocked への付け替えを行う。
- 閾値を超えて止まっている in-progress と、needs-human の一覧を shepherd 🧑‍🌾 に報告する。
- dispatch するセッションはスキル実行だけを指示するため、on the web の環境に farm プラグインをインストールしておく必要がある。
  - 対象リポジトリの on the web の環境で、farm@cc-farm（と依存先の pstack）がインストール済みの状態にする。
  - スキルを起動できなかったセッションは、失敗として扱う。

### patrol 🐕

```
/farm:collie-patrol
```

- 全 open Issue を詳細度とステータスで集計し、件数を shepherd 🧑‍🌾 に報告する。
- 調査待ち（farm:status:needs-investigation）の Issue すべてに、調査を dispatch する。
  - 構想 Issue（farm:kind:concept）は survey に、それ以外は sniff に dispatch する。
- 提案済み（farm:status:proposed）の Issue に、次の dispatch を行う。
  - 最新コメントが shepherd 🧑‍🌾 などのユーザーのコメントなら、sniff（構想 Issue は survey）に再調査を dispatch する。
  - 最新の方針提案に shepherd 🧑‍🌾 の +1 リアクションがあれば、adopt に採用を dispatch する。
- 閾値を超えて調査中のまま止まっている Issue と、dispatch の対象にならない提案済み（farm:status:proposed）の muster 待ちの Issue を報告する。

### mend 🐑

```
/farm:sheep-mend <PR番号>
```

- changes requested のレビューコメントに対応し、各スレッドに種別マーカー付きで返信し、レビュー待ち（farm:status:in-review）に戻す。
- 質問の返信がある場合は、人間の判断待ち（farm:status:needs-human）にする。
- 対象 Issue のスコープを明らかに逸脱しているコメントは、新規 Issue として起票し、スレッドに Issue の URL と逸脱ポイントを返信する。

### sniff 🐑

```
/farm:sheep-sniff <issue番号>
```

- 実装に着手できないレベルの Issue（idea / draft）を調べ、結果を提案コメントとして残し、提案済み（farm:status:proposed）にする。
- 到達できる一番上のゴールを狙う。ゴールは、方針提案、調査報告、質問リストの3つ。
- 提案済みの Issue に、ユーザーの最新コメントがある場合は、その内容を設計に取り込む。提案への同意なら設計を進めず、軽微な変更つきの同意ならその変更を反映した提案を投稿してから、adopt に採用を dispatch する。
- Issue 本文の書き換えと実装はしない。

### adopt 🐑

```
/farm:sheep-adopt <issue番号>
```

- 提案済み（farm:status:proposed）の Issue の最新の方針提案を採用し、本文の要件・完了条件・範囲外・未確定事項に反映し、ready にする。
- 調査報告・質問リストの提案は対象外。

### survey 🐑

```
/farm:sheep-survey <構想issue番号>
```

- 構想 Issue（farm:kind:concept）の現状を、実装・マージ済み PR・既存のタスク Issue と照らして把握する。
- カバレッジ対応表とタスク分割案を提案コメントとして残し、提案済み（farm:status:proposed）にする。
- タスク Issue の起票、構想 Issue 本文の書き換え、ready 化はしない。

### trail 🐑

```
/farm:sheep-trail <PR番号>
```

- 他の PR のマージで base より behind になった PR に base を取り込み、コンフリクトの解消と CI のパスまで進め、レビュー待ち（farm:status:in-review）に戻す。
- 解消できない場合は、人間の判断待ち（farm:status:needs-human）にする。

### stack 🐑

```
/farm:sheep-stack <issue番号>
```

- graze、mend、trail が Issue を in-review にした直後に呼び出される。
- Issue が構想 Issue（farm:kind:concept）の sub-issue で、すべてのタスクの PR が揃っていれば、open な PR を依存順（同順は Issue 番号順）に並んだ1つの Stack にまとめる。
- 下の PR のブランチを上の PR に取り込み、コンフリクトの解消まで行う。人間の判断が要る場合は、Stack を作らず、人間の判断待ち（farm:status:needs-human）にする。
- 構想 Issue の sub-issue でない場合や、PR が揃っていない場合は、何もしない。
