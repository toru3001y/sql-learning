# 0-4 A5:SQL Mk-2 からの接続と、学習の前提の実機確認

## 学習目標

- A5:SQL Mk-2（以下 A5M2）から、学習用 DB（`localhost:25432` の `shop`）に learner で接続できる
- Windows 側の PostgreSQL 17.5 と取り違えない接続設定にできる
- SQL エディタで、カーソル位置の 1 文だけを実行できる
- Phase 1 以降の前提になる A5M2 の挙動（NULL の表示、トランザクション）を、自分の環境で確認して記録できる

## 前提

- 0-3 までが終わっている
- `\password learner` で learner のパスワードを設定済み

## 1. 接続の設定値

A5M2 で、データベースの追加から「PostgreSQL（直接接続）」を選び、次の値を入力します。A5M2 は、PostgreSQL にクライアントライブラリなしで直接接続できます。

| 項目 | A5M2 での表記 | 値 |
|---|---|---|
| サーバー（ホスト） | `ServerName` | `localhost` |
| ポート | `Port` | `25432` |
| データベース | `Database` | `shop` |
| ユーザー | 【未記録】 | `learner` |
| パスワード | 【未記録】 | 0-3 で `\password learner` に入力したもの |

「A5M2 での表記」の列は、作成環境（A5M2 2.21.2）で利用者が確認したものです。ユーザーとパスワードの欄の表記は記録していません。

### ポートは必ず 25432 にする

同じ PC の Windows には、学習とは関係のない PostgreSQL 17.5 が 5432 番で動いています。ポートを既定の 5432 のままにすると、そちらに接続しようとします。

### 接続名の付け方

A5M2 に登録する接続には、学習用と分かる名前を付けてください。

```
【学習】PG18-Docker shop (25432)
```

- 名前に**バージョン（PG18）・置き場所（Docker）・ポート（25432）**を入れておくと、PostgreSQL 17.5 の接続と一覧で並んだときに区別できます。
- Phase 4 以降ではデータを変更・削除します。実行する前に、どの接続を使っているかを必ず確認してください。

## 2. 接続を確認する

接続したら、SQL エディタで次を実行します。

```sql
SELECT version(), current_user, current_database();
```

コンテナ内の psql で同じ SQL を実行した結果は、次のとおりです。

```
                                                      version                                                       | current_user | current_database 
--------------------------------------------------------------------------------------------------------------------+--------------+------------------
 PostgreSQL 18.6 (Debian 18.6-1.pgdg13+2) on x86_64-pc-linux-gnu, compiled by gcc (Debian 14.2.0-19) 14.2.0, 64-bit | learner      | shop
(1 row)
```

A5M2 で、`version` が `PostgreSQL 18.x`、`current_user` が `learner`、`current_database` が `shop` になっていれば、正しく接続できています。`PostgreSQL 17.5` と表示された場合は、Windows 側の DB に接続しています。すぐに切断して、ポートを確認してください。

## 3. SQL エディタでの実行方法

- SQL を実行するには、メニューの [SQL(S)]-[実行(R)] を選ぶか、`Ctrl+Enter` を押します。
- SQL エディタに複数の SQL を並べた場合、どこまで実行するかを次の 4 つから選べます。

| 実行モード | 実行される範囲 |
|---|---|
| プロシージャ | テキスト全体をサーバーに送る |
| キャレット位置（既定） | キャレット（カーソル）がある位置の SQL だけ |
| キャレット位置以降 | キャレット位置の SQL から後ろを順に実行する |
| 先頭からすべて | 先頭の SQL から順にすべて実行する |

SQL の区切りは、セミコロン `;`・`/` だけの行・`GO` だけの行から選べます。この教材では、セミコロンを使います。

この教材の演習では、**「キャレット位置」で 1 文ずつ実行する**使い方を基本にします。解答をいくつも同じエディタに書き溜めても、カーソルを置いた 1 文だけが実行されます。

## 4. 実機確認

次の 7 点を、自分の環境で確認してください。確認課題（`exercises.md`）の Q0-4-01〜05 が、それぞれの手順です。

| # | 確認すること | なぜ必要か | 確認課題 |
|---|---|---|---|
| 1 | A5M2 から PostgreSQL 18 に接続できるか（サーバーの `password_encryption` は `scram-sha-256`） | 学習全体の前提 | Q0-4-01 |
| 2 | ポートを 127.0.0.1 に限定した状態で接続できるか | 0-1 の設定が意図どおりに効いているか | Q0-4-01 |
| 3 | 接続にパスワードが本当に使われているか | 下の注意を参照 | Q0-4-01 |
| 4 | NULL と空文字列を見分けられるか | 1-3 の前提 | Q0-4-03 |
| 5 | カーソル位置の 1 文だけを実行できるか | 演習の進め方の前提 | Q0-4-02 |
| 6 | トランザクションの扱い（自動でコミットされるか、BEGIN / ROLLBACK がどう効くか） | Phase 4 と Phase 6 の前提 | Q0-4-04, Q0-4-05 |
| 7 | A5M2 のセッションのタイムゾーンが `Asia/Tokyo` か、日時がどう表示されるか | 1-6 と、日時を扱うすべての演習の前提 | Q0-4-01 |

### 確認 3 が必要な理由

コンテナの中の認証設定（`pg_hba_file_rules`）を確認すると、次のようになっていました。

```
 type  |   database    | user_name |  address  |  auth_method  
-------+---------------+-----------+-----------+---------------
 local | {all}         | {all}     |           | trust
 host  | {all}         | {all}     | 127.0.0.1 | trust
 host  | {all}         | {all}     | ::1       | trust
 local | {replication} | {all}     |           | trust
 host  | {replication} | {all}     | 127.0.0.1 | trust
 host  | {replication} | {all}     | ::1       | trust
 host  | {all}         | {all}     | all       | scram-sha-256
(7 rows)
```

- コンテナ内部の 127.0.0.1 からの接続は、パスワードなしで通ります（trust）。
- それ以外のアドレスからの接続には、パスワード（scram-sha-256）が必要です。
- pg_hba は、条件が合う**最初の 1 行だけ**を使います。認証に失敗しても、次の行は試されません。

  > The first record with a matching connection type, client address, requested database, and user name is used to perform authentication. There is no "fall-through" or "backup"

- A5M2 からの接続は Docker Desktop が転送します。そのため、コンテナ内でどの送信元アドレスに見えるかは、実際に接続してみないと分かりません。

作成環境で A5M2 から接続しているときに、サーバー側で `pg_stat_activity` を確認した結果は次のとおりです。

```
 pid | usename | datname | client_addr |  application_name  |        started_jst         | state 
-----+---------+---------+-------------+--------------------+----------------------------+-------
 406 | learner | shop    | 172.26.0.1  | A5:SQL Mk-2 2.21.2 | 2026-09-25 18:26:21.643319 | idle
(1 row)
```

- 送信元は `172.26.0.1` でした。これは Compose のネットワーク `sql-learning_default`（`172.26.0.0/16`）のゲートウェイのアドレスです（`docker network inspect` で確認）。
- `127.0.0.1` と `::1` の trust の行には合わないので、最後の `scram-sha-256` の行が適用されます。
- ネットワークのアドレスは環境によって変わることがあります。自分の環境で確かめるには、A5M2 で `SELECT inet_client_addr();` を実行します。

わざと間違ったパスワードで A5M2 から接続すると、A5M2 には `Authentication failed` と表示されて、接続が拒否されました。そのときのサーバーのログ（`docker compose logs db`）は次のとおりです。

```
FATAL:  password authentication failed for user "learner"
DETAIL:  Connection matched file "/var/lib/postgresql/18/docker/pg_hba.conf" line 128: "host all all all scram-sha-256"
```

`DETAIL` に、どの行が適用されたかが表示されています。A5M2 からの接続では、パスワード認証（scram-sha-256）が効いています。

## 5. 実機確認の記録

利用者の実機確認の結果です（2026-09-25）。Phase 1 以降の章は、この記録を前提にして書きます。

| # | 結果 |
|---|---|
| A5M2 のバージョン | 2.21.2（サーバー側の `pg_stat_activity` の `application_name` が `A5:SQL Mk-2 2.21.2`） |
| 接続ダイアログの項目名 | `ServerName=localhost`、`Port=25432`、`Database=shop`（1 節の表に反映）。ユーザーとパスワードの欄の表記は未記録 |
| 1〜2 接続 | 接続できた（ポートの公開を 127.0.0.1 に限定した状態で、learner / shop に接続） |
| 3 送信元アドレスとパスワード認証 | 送信元は `172.26.0.1`（Compose のネットワーク `172.26.0.0/16` のゲートウェイ）。`127.0.0.1` ではないので、pg_hba の最後の行（scram-sha-256）が適用される。間違ったパスワードでは A5M2 に `Authentication failed` と表示されて拒否され、サーバーのログにも、scram-sha-256 の行に当たったことが記録された（4 節） |
| 4 NULL と空文字列の表示 | 区別できる。NULL は `« NULL »` と薄い色で表示され、空文字列は空欄。薄いので見落としやすい |
| 5 カーソル位置の実行 | 3 文を並べ、2 文目にカーソルを置いて `Ctrl+Enter` を押すと、2 文目（`second` / `2`）だけが実行された |
| 6 トランザクション | 既定では、SQL エディタで実行した UPDATE がすぐにコミットされる（別のセッションから変更が見え、サーバー側のセッションの状態も `idle`）。SQL エディタで `BEGIN;` を実行すると、その後の UPDATE は別のセッションから見えなくなり、`ROLLBACK;` で取り消せた。SQL の `BEGIN;` / `ROLLBACK;` は psql と同じように効く |
| 7 タイムゾーンと日時の表示 | `SHOW TimeZone` は `Asia/Tokyo`。timestamptz は `2025/10/01 0:15:00` のように、日本時間で、タイムゾーン表記（`+09`）なしで表示される |

## 6. psql の出力と A5M2 の表示の違い

- 各章の `answers.md` に載せている実行結果は、コンテナ内の psql で取得したものです。見た目は A5M2 の結果表示（表形式のグリッド）とは違います。
- psql の出力では、最後に `(n rows)` と件数が表示されます。
- NULL は `(null)` と表示しています（0-2 の `\pset null '(null)'`）。A5M2 では、同じ NULL が `« NULL »` と薄い色で表示されます（確認 4）。空文字列は、どちらでも空欄です。
- `timestamptz` の列は、セッションのタイムゾーンで表示されます。0-3 で shop のタイムゾーンの既定値を `Asia/Tokyo` にしたので、psql では日本時間で表示されます。

  ```
   id |       ordered_at       
  ----+------------------------
   25 | 2025-10-01 00:15:00+09
   43 | 2026-03-01 08:40:00+09
  (2 rows)
  ```

- A5M2 のセッションも `Asia/Tokyo` になっていました（確認 7）。ただし表示形式が違います。A5M2 では、同じ値が次のように表示されます。

  ```
  id    ordered_at
  25    2025/10/01 0:15:00
  43    2026/03/01 8:40:00
  ```

  - 日付が `/` で区切られ、時の先頭の 0 が付かず、タイムゾーン表記（`+09`）もありません。
  - 値そのものは同じです。`answers.md` の psql の出力と見比べるときは、表示形式の違いだけだと考えてください。
- タイムゾーンが日時の計算や比較に与える影響は、1-6 で扱います。

## まとめ

- A5M2 からは `localhost:25432` の `shop` に learner で接続する。接続名にバージョンとポートを入れて、Windows の PostgreSQL 17.5 と区別する
- 演習では「キャレット位置」の実行モードで、1 文ずつ実行する
- NULL の表示とトランザクションの扱いは、実機で確認した結果を記録し、Phase 1 以降の前提にする

## 参照した公式ドキュメント

- A5:SQL Mk-2 公式サイト（PostgreSQL への直接接続。取得時の最新版の表記は 2.21.1。作成時に利用者が使っていたのは 2.21.2）
  https://a5m2.mmatsubara.com/
- A5:SQL Mk-2 ヘルプ「SQL の実行」（実行方法、実行モード、SQL の区切り）
  https://a5m2.mmatsubara.com/help/SQLEditor/runSql.ado.html
- A5:SQL Mk-2 ヘルプ「トランザクション」（トランザクションの開始・コミット・ロールバックのメニュー）
  https://a5m2.mmatsubara.com/help/DBTree/transaction.html
- The pg_hba.conf File（最初に条件が合った行だけが使われること）
  https://www.postgresql.org/docs/18/auth-pg-hba-conf.html
- ALTER DATABASE（`SET` で設定するのはセッションの既定値であること）
  https://www.postgresql.org/docs/18/sql-alterdatabase.html
- postgres イメージの README（host 接続の既定の認証方式は scram-sha-256）
  https://github.com/docker-library/docs/blob/master/postgres/README.md
