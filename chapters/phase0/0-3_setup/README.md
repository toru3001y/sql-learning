# 0-3 DB とロールの作成、学習用スキーマとサンプルデータの投入

## 学習目標

- スーパーユーザーを使わずに学習するための、ロールと DB を作成できる
- パスワードを、履歴やログに平文で残さない方法で設定できる
- `reset.sql` で、学習用のテーブルとサンプルデータを作成・復元できる

## 1. ロールの設計

| ロール | 属性 | 用途 |
|---|---|---|
| `postgres` | スーパーユーザー | 環境の構築（この章の 2〜5 節）だけに使う |
| `learner` | ログインできるだけ（スーパーユーザーではない） | Phase 1 以降の学習すべて。A5M2 からもこのロールで接続する |

公式ドキュメントは、スーパーユーザーについて次のように書いています。

> A database superuser bypasses all permission checks, except the right to log in. This is a dangerous privilege and should not be used carelessly; it is best to do most of your work as a role that is not a superuser.

誤って DB やロールを消すような操作も、スーパーユーザーならそのまま実行されてしまいます。そのため、普段の学習には使いません。アプリケーションから接続するときも同じ考え方をします（9-3 で扱います）。

## 2. 学習用ロールを作る

`postgres` で psql に接続します。まず PowerShell で次の行を入力して Enter を押します。

```powershell
docker compose exec db psql -U postgres
```

次のように表示され、プロンプトが `postgres=#` に変わったら、psql の中に入っています。

```
psql (18.6 (Debian 18.6-1.pgdg13+2))
Type "help" for help.

postgres=#
```

**ここから先（この章の 5 節の終わりまで）は、PowerShell ではなく、この `postgres=#` の後ろに入力します。**

`docker compose exec ...` と psql の中のコマンドを 1 行にまとめて PowerShell に入力すると、動きません。たとえば `docker compose exec db psql -U postgres \password learner` のように入力すると、psql は `postgres\password` をユーザー名だと解釈します。その結果、次のエラーになります（コンテナのログで確認したもの）。

```
FATAL:  role "postgres\password" does not exist
```

```sql
CREATE ROLE learner LOGIN;
```

`CREATE ROLE` で属性を省略すると、既定値は次のとおりです。

| 属性 | 既定値 |
|---|---|
| SUPERUSER | `NOSUPERUSER` |
| CREATEDB | `NOCREATEDB` |
| CREATEROLE | `NOCREATEROLE` |
| LOGIN | `NOLOGIN` |

ログインはできないと困るので、`LOGIN` だけを付けます。

## 3. パスワードを設定する

続けて、psql のメタコマンド `\password` で、learner のパスワードを設定します。

```
postgres=# \password learner
```

新しいパスワードの入力を 2 回求められます。同じものを 2 回入力してください。入力した文字は画面に表示されません。

- **ここで入力するのは learner 用の新しいパスワードです。** `secrets/postgres_password.txt`（スーパーユーザー postgres のパスワード）とは別のものにしてください。A5M2 の接続設定に保存するのは learner のパスワードなので、別にしておけば、仮にそれが漏れてもスーパーユーザーの権限までは渡りません。
- **入力したパスワードは、A5M2 から接続するときに使います。**
- このパスワードはどのファイルにも書かれないので、忘れた場合は `\password learner` でもう一度設定し直してください。

### `CREATE ROLE ... PASSWORD '...'` を使わない理由

公式ドキュメントでは、SQL でパスワードを平文のまま指定することについて、次のように注意しています。

> The password will be transmitted to the server in cleartext, and it might also be logged in the client's command history or the server log.

`\password` は、入力されたパスワードを暗号化してから `ALTER ROLE` としてサーバーに送ります。そのため、パスワードが平文でコマンド履歴やサーバーログに残りません。

## 4. 学習用 DB を作る

```sql
CREATE DATABASE shop OWNER learner;
```

`OWNER` で所有者を learner にしておくと、learner はこの DB の `public` スキーマにテーブルを作れます。

- PostgreSQL 15 以降では、`public` スキーマの所有者は `pg_database_owner` というロールです。
- `pg_database_owner` には、暗黙のメンバーが常に 1 人だけいます。その DB の所有者です。

`\c shop` で shop に接続を切り替えてから `\dn+ public` を実行すると、次のように表示されます。

```
                                       List of schemas
  Name  |       Owner       |           Access privileges            |      Description       
--------+-------------------+----------------------------------------+------------------------
 public | pg_database_owner | pg_database_owner=UC/pg_database_owner+| standard public schema
        |                   | =U/pg_database_owner                   | 
(1 row)
```

- `pg_database_owner=UC` … DB の所有者（ここでは learner）は、USAGE（`U`）と CREATE（`C`）を持つ
- `=U` … それ以外の全員（PUBLIC）は、USAGE だけを持つ

## 5. タイムゾーンの既定値を設定する

続けて、postgres のまま、shop DB のタイムゾーンの既定値を日本時間にします。

```sql
ALTER DATABASE shop SET timezone = 'Asia/Tokyo';
```

**なぜ必要か**

- コンテナの PostgreSQL は、タイムゾーンの既定値が `Etc/UTC` です（`SHOW TimeZone` で確認）。
- `TimeZone` は、タイムスタンプを表示したり解釈したりするときに使われる設定です。
- この教材のサンプルデータは、日本時間で書いています。UTC のままだと、たとえば `2025-10-01 00:15+09` に受けた注文が `2025-09-30 15:15:00+00` と表示され、日付も月も変わって見えます。

**効く範囲**

- `ALTER DATABASE ... SET` で変えるのは、その DB の**セッションの既定値**です。設定した後に始まったセッションから有効になります。今接続しているセッションには効きません。
- ロールごとの設定（`ALTER ROLE ... SET`）があると、そちらが優先されます。
- DB ごとの設定なので、`postgres` DB は `Etc/UTC` のままです。
- 実行できるのは、DB の所有者かスーパーユーザーだけです。

設定できたかは、`\drds` で確認できます。

```
           List of settings
 Role | Database |      Settings       
------+----------+---------------------
      | shop     | TimeZone=Asia/Tokyo
(1 row)
```

この設定は DB に対するものです。`reset.sql` でテーブルを作り直しても消えません。

ここまで終わったら `\q` で psql を終了します。

## 6. テーブルとサンプルデータを投入する

ここからは learner で作業します。`sql/` フォルダは、コンテナ内の `/sql` にマウントしてあります（0-1）。

```powershell
docker compose exec -T db psql -U learner -d shop -f /sql/reset.sql
```

実行結果（1 回目）:

```
BEGIN
DROP TABLE
psql:/sql/reset.sql:10: NOTICE:  table "order_items" does not exist, skipping
psql:/sql/reset.sql:10: NOTICE:  table "orders" does not exist, skipping
psql:/sql/reset.sql:10: NOTICE:  table "products" does not exist, skipping
psql:/sql/reset.sql:10: NOTICE:  table "categories" does not exist, skipping
psql:/sql/reset.sql:10: NOTICE:  table "customers" does not exist, skipping
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
INSERT 0 20
INSERT 0 10
INSERT 0 30
INSERT 0 60
INSERT 0 146
 setval 
--------
     20
(1 row)

 setval 
--------
     10
(1 row)

 setval 
--------
     30
(1 row)

 setval 
--------
     60
(1 row)

COMMIT
```

1 回目はテーブルがまだないので、`DROP TABLE IF EXISTS` が NOTICE を出して飛ばします。これはエラーではありません。

### -d を忘れた場合

```powershell
docker compose exec -T db psql -U learner -f /sql/reset.sql
```

```
psql: error: connection to server on socket "/var/run/postgresql/.s.PGSQL.5432" failed: FATAL:  database "learner" does not exist
```

`-d` を省略すると、psql はユーザー名と同じ名前の DB（`learner`）に接続しようとします。そのような DB はないのでエラーになります。

## 7. reset.sql の中身

```sql
\set ON_ERROR_STOP on

BEGIN;

DROP TABLE IF EXISTS order_items, orders, products, categories, customers;

\ir schema.sql
\ir seed.sql

COMMIT;
```

| 行 | 意味 |
|---|---|
| `\set ON_ERROR_STOP on` | エラーが起きたら、その場でスクリプトを止める。止まったときの psql の終了コードは 3 |
| `BEGIN` 〜 `COMMIT` | 削除から投入までを 1 つのトランザクションにする。途中で止まった場合は COMMIT されないので、変更は何も反映されない |
| `DROP TABLE IF EXISTS ...` | 学習用の 5 テーブルを削除する。互いに外部キーで参照し合っているが、5 つをまとめて 1 文で削除しているので、CASCADE なしで削除できる（実行結果で確認済み） |
| `\ir schema.sql` / `\ir seed.sql` | スクリプトと同じフォルダにあるファイルを読み込んで実行する（`\ir` は、スクリプトの場所を基準に相対パスを解決する） |

`reset.sql` は psql 専用です。`\set` と `\ir` は psql のメタコマンドなので、A5M2 では実行できません。

### schema.sql と seed.sql

- `schema.sql` … 5 つのテーブルの `CREATE TABLE` だけを書いたファイル。Phase 4 で、自分で書いた DDL と見比べるのに使う
- `seed.sql` … サンプルデータ
  - `id` の値は、解答の中で固定値として参照できるように、明示的に入れている
  - 最後の `setval` は、id の自動採番の続きを、投入した最大値の次に合わせるためのもの（4-3 で扱う）

## 8. 投入できたか確認する

```powershell
docker compose exec -T db psql -U learner -d shop -c "\dt"
```

実行結果:

```
             List of tables
 Schema |    Name     | Type  |  Owner  
--------+-------------+-------+---------
 public | categories  | table | learner
 public | customers   | table | learner
 public | order_items | table | learner
 public | orders      | table | learner
 public | products    | table | learner
(5 rows)
```

テーブルの所有者は learner です。件数の確認は、確認課題 Q0-3-02 で行います。

## 9. データを元に戻したいとき

学習中にデータを変更したり消したりしても、`reset.sql` をもう一度実行すれば、5 つのテーブルが初期状態に戻ります。ボリュームを削除する必要はありません。

```powershell
docker compose exec -T db psql -U learner -d shop -f /sql/reset.sql
```

### reset.sql が消さないもの、失敗する場合

- `reset.sql` が削除するのは、上の 5 テーブルだけです。学習中に自分で作ったテーブルは残ります。
- 自分で作ったテーブルが、外部キーで 5 テーブルのどれかを参照している場合は、`reset.sql` が失敗します。

  ```
  BEGIN
  psql:/sql/reset.sql:10: ERROR:  cannot drop desired object(s) because other objects depend on them
  DETAIL:  constraint my_notes_customer_id_fkey on table my_notes depends on table customers
  HINT:  Use DROP ... CASCADE to drop the dependent objects too.
  ```

  - このとき psql の終了コードは 3 で、変更は何も反映されていません（データは reset.sql を実行する前のままです）。
  - 参照している自作のテーブル（上の例では `my_notes`）を先に削除してから、もう一度実行してください。

## まとめ

- 学習には、スーパーユーザーではない `learner` ロールと、learner が所有する `shop` DB を使う
- パスワードは `\password` で設定する。平文の SQL で指定すると、履歴やログに残るおそれがある
- DB の所有者は、PostgreSQL 15 以降の `public` スキーマにテーブルを作れる（`pg_database_owner` として CREATE 権限を持つ）
- `ALTER DATABASE shop SET timezone = 'Asia/Tokyo'` で、shop のセッションのタイムゾーンの既定値を日本時間にする。効くのは新しいセッションから
- `reset.sql` は、5 テーブルの作り直しとデータの投入を 1 つのトランザクションで行う。途中で失敗したら何も変わらない

## 参照した公式ドキュメント

- Role Attributes（スーパーユーザーの扱い）
  https://www.postgresql.org/docs/18/role-attributes.html
- CREATE ROLE（属性の既定値、平文のパスワードについての注意）
  https://www.postgresql.org/docs/18/sql-createrole.html
- CREATE DATABASE（OWNER、作成に必要な権限）
  https://www.postgresql.org/docs/18/sql-createdatabase.html
- ALTER DATABASE（`SET` によるセッションの既定値、ロールごとの設定が優先されること、実行できるロール）
  https://www.postgresql.org/docs/18/sql-alterdatabase.html
- Client Connection Defaults（`TimeZone`）
  https://www.postgresql.org/docs/18/runtime-config-client.html
- Predefined Roles（`pg_database_owner`）
  https://www.postgresql.org/docs/18/predefined-roles.html
- Schemas（スキーマと権限）
  https://www.postgresql.org/docs/18/ddl-schemas.html
- psql（`\password`、`\ir`、`ON_ERROR_STOP` と終了コード 3、`-f`）
  https://www.postgresql.org/docs/18/app-psql.html
- DROP TABLE（IF EXISTS、複数テーブルの指定、外部キーから参照されているときの CASCADE）
  https://www.postgresql.org/docs/18/sql-droptable.html
- シーケンス操作関数（`setval`）、`pg_get_serial_sequence`（IDENTITY 列にも使える）
  https://www.postgresql.org/docs/18/functions-sequence.html
  https://www.postgresql.org/docs/18/functions-info.html

psql に入ったときの表示（2 節）は、利用者の環境で表示されたものです。`\password` でパスワードが設定されたことは、`pg_authid` で「パスワードが設定されているか」「SCRAM-SHA-256 形式か」を確かめて確認しました（パスワードの値は表示していません）。【未確認】パスワードを入力するときのプロンプトの文言は、記録していません。
