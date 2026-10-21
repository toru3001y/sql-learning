# Phase 0〜4 章設計（承認済み：2026-09-25、実行環境を Docker Desktop + A5M2 に更新）

## 1. 確認済み事実（2026-09-25 にチャットで取得したもの）

注意：以下は過去のチャットでの確認結果であり、Claude Code 側から見れば一次情報ではない。各章の作成時に、根拠 URL を必ず取得し直すこと。

### docker-library の postgres イメージ README

出典: https://github.com/docker-library/docs/blob/master/postgres/README.md

- **PGDATA とボリュームの位置**
  - PostgreSQL 18 以降、PGDATA はバージョンごとのパスに変わった。18 では `/var/lib/postgresql/18/docker`
  - VOLUME の宣言も `/var/lib/postgresql` に変わっている。マウントはこの新しい位置に向ける
- **環境変数**
  - 必須は `POSTGRES_PASSWORD` だけ
  - Docker 固有の変数は、データディレクトリが空の状態で起動したときだけ効果がある
- **パスワードのファイル渡し**
  - `_FILE` 版の環境変数でファイルから値を読み込める（例: `POSTGRES_PASSWORD_FILE=/run/secrets/...`）
  - 対応しているのは `POSTGRES_INITDB_ARGS` / `POSTGRES_PASSWORD` / `POSTGRES_USER` / `POSTGRES_DB`
- **初期化スクリプト**
  - `/docker-entrypoint-initdb.d` のスクリプトは、データディレクトリが空の状態で起動したときだけ実行される
- **認証**
  - コンテナ内の Unix ソケット接続には trust 認証が設定されている（コンテナ内からの接続ではパスワード不要）
  - 別のホストやコンテナから接続するときはパスワードが必要
  - host 接続の認証方式は、指定しなければ scram-sha-256（14 以降）
- **タグ表記のずれ**
  - README のタグ一覧では 18 系が `18.4`、17 系が `17.10` と表記されている
  - 一方、postgresql.org の Versioning Policy では 18 系の最新マイナーが 18.6
  - README の更新が追いついていない可能性がある

### Docker Compose の secrets

出典: https://docs.docker.com/compose/how-tos/use-secrets/

- secrets はコンテナ内の `/run/secrets/<secret_name>` にファイルとしてマウントされる
- トップレベルの `secrets`（`file:` でファイルを指定）で定義し、各サービスの `secrets` 属性で参照する、という2段階の構成

### Docker Desktop のポート公開

出典: https://docs.docker.com/desktop/features/networking/

- `-p` で公開したコンテナのポートは、ホストの localhost で使えるようになる
- ホストで既にそのポートを使っているサービスがある場合は、別のホストポートに割り当てれば衝突を避けられる（例: `-p 8000:80`）
- ホストからの受信接続は、Docker Desktop のバックエンドプロセス（Windows では `com.docker.backend`）を通って VM 内に転送される

### docker compose exec

出典: https://docs.docker.com/reference/cli/docker/compose/exec/

- デフォルトで対話モードになり、TTY も割り当てる
- スクリプトの中で使う場合などは、`-T` で TTY の割り当てを止められる

### psql（PostgreSQL 18）

出典: https://www.postgresql.org/docs/18/app-psql.html

- `-U` で接続するユーザー、`-d` で接続する DB を指定する
- `-f` はファイルからコマンドを読み込み、処理し終えた時点で終了する。`-f` を使うとエラーメッセージに行番号が付く
- `\i` はファイルの内容を、キーボードから入力したのと同じように実行する
- `\pset null` で NULL の表示文字列を変えられる。デフォルトでは NULL は何も表示されず、空文字列と見分けがつかない
- `-V` / `--version` は psql 自身のバージョンを表示して終了する

### A5:SQL Mk-2

出典: https://a5m2.mmatsubara.com/

- PostgreSQL には、クライアントライブラリなしで直接接続できる
- SQL エディタで SQL を実行できる。Ctrl+Space でテーブル名や列名の入力補完ができる
- 「;」だけの行などで区切った複数の SQL を、カーソル位置の1文だけ、カーソル位置以降、全体、のいずれかを選んで実行できる
- PostgreSQL の実行計画を表示する機能がある
- 最新版は Version 2.21.1（2026-03-06 リリース）

scram-sha-256 への対応については、公式掲示板の 2020 年のスレッドで、作者が「Version 2.14 系で既に scram-sha-256 で接続できている」と回答している（ https://a5m2.mmatsubara.com/wp/?topic=postgresql-scram-sha-256-%E3%81%AE%E5%AF%BE%E5%BF%9C ）。PostgreSQL 18 との組み合わせは未確認。

### INSERT 構文（RETURNING の OLD / NEW）

出典: PostgreSQL 18.4 Documentation の man page（openSUSE で配布されている版。postgresql.org 上のページは未取得）
https://manpages.opensuse.org/Tumbleweed/postgresql18/INSERT.7pg18.en.html

- 18 の構文に `ON CONFLICT` と `RETURNING WITH ( { OLD | NEW } AS output_alias ... )` がある
- これが 18 で追加された機能であることは、二次情報（Crunchy Data の記事。PG18 のリリースノートを引用: https://www.crunchydata.com/blog/postgres-18-old-and-new-in-the-returning-clause ）で確認しただけ
- 4-5 の作成時に、postgresql.org の 18 のページとリリースノート本体で再確認すること

### 利用者の環境（利用者本人から聞いた事実）

- Docker は Docker Desktop を使っている
- Windows に PostgreSQL 17.5 がローカルにインストールされている（学習には使わない）
- ポート 5432 / 5434 / 3307 は使用中
- SQL の実行には A5M2 を使いたい。SQL ファイルを配置して実行する方法は使いたくない

## 2. 環境設計

- **イメージ**: `postgres:18`（メジャーバージョンだけを固定）
  - 実際に動いているマイナーバージョンは、0-1 で `SELECT version()` を実行して記録する
- **データ**: 名前付きボリュームを `/var/lib/postgresql` にマウントする
- **パスワード**
  - Compose の secrets で渡し、`POSTGRES_PASSWORD_FILE=/run/secrets/<name>` で読み込ませる
  - 実体は `secrets/postgres_password.txt`（`.gitignore` の対象。作成は利用者が行う）
- **ポート**: ホストの `25432` をコンテナの `5432` に割り当てる
  - 理由: 5432 / 5434 / 3307 は Windows 側で使用中のため
  - 25432 が空いているかは、0-1 の起動時に確認する
  - 公開を 127.0.0.1 に限定する方針。記法と、Docker Desktop でそれが意図どおりに効くかは【未確認】（0-1 で確認）
- **SQL ファイル**: `./sql` をコンテナ内に読み取り専用でマウントする
  - 用途は Claude Code の検証と、`reset.sql` の実行
  - マウント先のパスは作成時に決める
- **初期化スクリプト（initdb.d）は使わない**
  - 理由: データディレクトリが空のときにしか実行されないため、学習中にデータを初期状態へ戻す手段にならない
  - 代わりに `reset.sql` を流して作り直す方式にする。ボリュームを削除する必要がない
  - initdb.d の仕組みそのものは、0-1 で知識として紹介する
- **ロール**
  - スーパーユーザーは環境の構築にだけ使う
  - 学習用には、スーパーユーザー権限を持たないロールと DB を 0-3 で作成する（名前は仮に `learner` / `shop`）
  - A5M2 からは学習用ロールで接続する
- **役割分担**

| 誰が | 何で | 何をする |
|---|---|---|
| 学習者 | A5M2（`localhost:25432`） | 演習の SQL を SQL エディタに直接書いて実行する |
| 学習者 | コンテナ内の psql | 環境構築（0-1〜0-3）のときだけ使う |
| Claude Code | コンテナ内の psql | 教材の SQL と解答の実行検証 |

## 3. サンプルスキーマ（受注管理）

| テーブル | 主な列 | 意図的に入れておくデータ（使う章） |
|---|---|---|
| customers | id, name, email, prefecture, birth_date, registered_at, referrer_id | birth_date が NULL の行（1-3）、紹介者を持つ顧客（3-3 の自己結合）、注文が1件もない顧客（3-2 の外部結合） |
| categories | id, name, parent_id | 親子関係（Phase 7 の再帰CTE で再利用） |
| products | id, category_id, name, price, stock, released_on, discontinued_at | 販売終了日が NULL の行、一度も売れていない商品（3-2、3-5） |
| orders | id, customer_id, ordered_at, status, shipped_at | キャンセル済みの注文、出荷日が NULL の注文 |
| order_items | order_id, line_no, product_id, quantity, unit_price | 注文時点の単価と現在の単価が違う行（価格の履歴を扱う設計論点。Phase 5 への伏線） |

- **データ量**: Phase 1〜4 では、結果を目で追えるように数十〜百数十行の手作りデータにする
- **問題数との兼ね合い**: 演習を多めに作るため、問題を作る中で必要なデータの偏り（同じ値の重複、境界値、NULL など）が見つかったら、seed の変更案として提示する（勝手に追加しない）
- **DDL の扱い**
  - Phase 0 では完成済みの DDL（`schema.sql`）を配布して使う
  - Phase 4 では同じスキーマを学習者が一から書き起こし、配布版と見比べる演習にする

## 4. 章設計

### 全章に共通するルール

- 演習の数と難易度の配分は CLAUDE.md の「演習のルール」に従う（Phase 1〜4 は各章 10〜15 問）
- 下の表の「演習の例」は、各章の問題の方向性を示すための代表例。問題の全量ではない

### Phase 0 環境構築（確認課題を各章 3〜5 問）

| 章 | 学習目標 | 主な内容 |
|---|---|---|
| 0-1 | compose で PostgreSQL 18 を起動し、データが永続化されていることを確認できる | compose.yaml の各項目の意味、secrets によるパスワード管理、ボリュームの位置、ホストポート 25432 への割り当てと空きの確認、`SELECT version()` による確認、コンテナを作り直してもデータが残ることの確認、initdb.d の仕組みの紹介 |
| 0-2 | 環境構築に必要な範囲で psql を使える | `docker compose exec` からの接続、よく使うメタコマンド（オブジェクトの一覧・定義の表示、`\pset null`）。学習者が psql を使うのは Phase 0 だけなので、最小限に留める |
| 0-3 | 学習用のロールと DB を作り、サンプルデータを投入できる | 学習用ロールと DB の作成、パスワードを対話入力で設定、`schema.sql` と `seed.sql` の投入、`reset.sql` による作り直し（投入を psql で行うか A5M2 で行うかは作成時に決める） |
| 0-4 | A5M2 から学習用 DB に接続し、以降の学習の前提を確認できる（必須） | 「PostgreSQL（直接接続）」で `localhost:25432` に接続する手順、Windows の PostgreSQL 17.5 と取り違えないための接続名の付け方、SQL エディタでの実行方法（カーソル位置の1文だけ実行する使い方）、下記の実機確認 |

**0-4 の実機確認**（結果を章に記録し、以降の章の前提にする）

- A5M2 2.21.1 から PostgreSQL 18（認証方式は scram-sha-256）に接続できるか
- ポートの公開を 127.0.0.1 に限定した状態で接続できるか
- A5M2 で NULL と空文字列を見分けられるか（1-3 の前提）
- A5M2 のトランザクションの扱い（自動コミットか、BEGIN / ROLLBACK がどう効くか。Phase 4 と Phase 6 の前提）

### Phase 1 単一テーブルの検索

| 章 | 学習目標 | 主な内容 | 演習の例 |
|---|---|---|---|
| 1-1 | SELECT の基本形を書ける | 列の指定、別名、式による列、`SELECT *` を避けるべき理由 | 税込価格の列を付けて商品を一覧にする |
| 1-2 | 条件を組み立てて絞り込める | 比較・論理演算子の優先順位、LIKE / ILIKE、BETWEEN、IN | 「A か B かつ C」で括弧の有無による結果の違いを確認する |
| 1-3 | NULL を正しく扱える | 三値論理、IS [NOT] NULL、COALESCE、NULLIF、IS DISTINCT FROM | 誕生日が未登録の顧客を含めた/含めない場合の件数の差を説明する |
| 1-4 | 並べ替えと件数の制限ができる | ORDER BY の複数キー、NULL の並び順、LIMIT / OFFSET、ORDER BY を付けない LIMIT の問題 | 価格が高い順の上位5件（同じ価格が並ぶ場合の扱いも考える） |
| 1-5 | 型を意識して書ける | 数値・文字列・日付時刻の型、CAST と `::` 記法、暗黙の型変換 | 整数どうしの割り算の結果を確認し、意図どおりの値を出す |
| 1-6 | 関数を使って値を加工できる | 文字列・数値・日付時刻の関数、timestamptz とセッションの TimeZone 設定 | 月別の受注件数を出す準備として、日付を切り詰める |
| 1-7 | 条件によって値を分岐させられる | 単純 CASE と検索 CASE、ELSE を省略したとき | 価格帯の区分を列として追加する |

1-6 では、コンテナのセッションの TimeZone を `SHOW TimeZone` で確認し、その値を教材全体の前提として固定する。

### Phase 2 集計

| 章 | 学習目標 | 主な内容 | 演習の例 |
|---|---|---|---|
| 2-1 | 集約関数と NULL の関係を説明できる | COUNT(*) と COUNT(列) の違い、SUM / AVG / MIN / MAX、0件のときの結果、FILTER 句 | ステータスごとの件数を1行で出す |
| 2-2 | グループごとに集計して絞り込める | GROUP BY、HAVING、WHERE と HAVING の使い分け | 注文が3回以上ある顧客を抽出する |
| 2-3 | 重複を除いて扱える | DISTINCT、COUNT(DISTINCT)、DISTINCT ON（PostgreSQL 拡張） | 顧客ごとの最新の注文を1行ずつ出す |
| 2-4 | 句の評価順序から、エラーや結果を説明できる | FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY の論理的な順序、別名を参照できる場所 | WHERE で別名を使ったときに出るエラーの理由を説明する |

2-4 の評価順序は、作成時に公式ドキュメントの SELECT のページ（処理手順の説明）で確認してから書く。

### Phase 3 複数テーブル

| 章 | 学習目標 | 主な内容 | 演習の例 |
|---|---|---|---|
| 3-1 | 内部結合を書ける | JOIN ... ON、USING、テーブルの別名、結合で行数が増える現象 | 注文明細に商品名と顧客名を付ける |
| 3-2 | 外部結合と条件の置き場所を使い分けられる | LEFT / RIGHT / FULL、条件を ON に置く場合と WHERE に置く場合の結果の差 | 注文が0件の顧客も含めて、顧客別の注文件数を出す |
| 3-3 | 自己結合と直積を使える | 自己結合、CROSS JOIN の用途（組み合わせの生成） | 顧客と、その紹介者の名前を並べる |
| 3-4 | サブクエリを使い分けられる | スカラー / 行 / テーブルのサブクエリ、相関サブクエリ、FROM 句のサブクエリ | 平均価格を超える商品を抽出する |
| 3-5 | 存在の判定を安全に書ける | EXISTS / NOT EXISTS、IN / NOT IN、NULL が混ざったときの挙動 | 一度も売れていない商品を、NOT IN と NOT EXISTS の両方で書いて比較する |
| 3-6 | 集合演算を使える | UNION / UNION ALL、INTERSECT、EXCEPT、列数と型の一致 | 2つの期間の購入者の差集合を出す |

### Phase 4 データ操作とDDL

| 章 | 学習目標 | 主な内容 | 演習の例 |
|---|---|---|---|
| 4-1 | 型を選んでテーブルを作れる | CREATE TABLE、text と varchar、numeric と浮動小数点型、timestamp と timestamptz の選び方 | customers を一から DDL で書き、配布版と比較する |
| 4-2 | 制約で不正なデータを防げる | NOT NULL / UNIQUE / CHECK / PRIMARY KEY / FOREIGN KEY、制約に名前を付ける | 数量が0以下の明細を CHECK で拒否する |
| 4-3 | 自動採番を扱える | IDENTITY 列、serial との違い、シーケンスの操作、OVERRIDING | 明示的に id を投入した後、採番がずれる現象を再現して修正する |
| 4-4 | 行の追加・更新・削除ができる | 複数行の INSERT、INSERT ... SELECT、他のテーブルを参照する UPDATE / DELETE、WHERE を付け忘れたときの被害と事前確認の手順 | キャンセルされた注文の明細を削除する（件数を事前に確認してから実行） |
| 4-5 | 変更した行を受け取れる | RETURNING、18 の構文にある OLD / NEW 参照（★★★） | 価格改定の前後の値を1文で取得する |
| 4-6 | UPSERT を書ける | ON CONFLICT DO NOTHING / DO UPDATE、EXCLUDED、衝突の対象の指定 | 在庫の取り込み処理を、何度実行しても同じ結果になるように書く |
| 4-7 | 既存のテーブルを変更できる | ALTER TABLE（列・制約の追加・変更・削除）、既存データがあるときの注意点 | NOT NULL の列を、既存データのあるテーブルに追加する |

4-4 と 4-7 には削除・変更の操作が含まれる。演習はすべて学習用 DB だけで行い、最後に `reset.sql` で元に戻す手順までを章に含める。

## 5. 未確認事項（作成時に一次情報または実機で確認する）

- Compose で、ホスト側の公開を 127.0.0.1 に限定する ports の記法と、Docker Desktop での効き方（0-1）
- ホストポート 25432 が空いているか（0-1。実機で確認）
- A5M2 の実機確認 4 点（0-4。上の表を参照）
- 2-4 の評価順序（PostgreSQL 18 の公式ドキュメント、SELECT のページ）
- 3-5 の NOT IN に NULL が混ざったときの挙動（公式ドキュメントと実行結果）
- 4-3 の IDENTITY 列と serial の差（公式ドキュメント）
- 4-5 の RETURNING の OLD / NEW（postgresql.org の 18 のページとリリースノートで再確認）
- 1-6 のコンテナのセッションの TimeZone（`SHOW TimeZone` の実行結果）
