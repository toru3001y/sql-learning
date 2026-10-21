# 0-2 psql の基本操作（環境構築に必要な範囲）

## 学習目標

- コンテナ内の psql に接続し、接続先を確認できる
- DB・ロール・テーブルの一覧や定義を、メタコマンドで表示できる
- NULL と空文字列を psql 上で見分けられる
- 対話しない形（1 回きりの実行）で SQL を実行できる

psql を使うのは Phase 0 の環境構築の間だけです。Phase 1 以降の SQL は A5M2 で書きます。ここでは、環境構築に必要な最小限だけを扱います。

## 1. psql に接続する

```powershell
docker compose exec db psql -U postgres
```

- `docker compose exec db` … サービス `db` のコンテナの中でコマンドを実行する。`docker compose exec` は既定で TTY を割り当てるので、そのまま対話的に操作できる
- `psql -U postgres` … ユーザー `postgres` で接続する。`-d` で DB を指定しなければ、ユーザー名と同じ名前の DB（ここでは `postgres`）に接続する

コンテナ内からの接続にはパスワードが不要です。公式イメージがコンテナ内部からの接続を trust 認証に設定しているためです。ホスト側（A5M2 など）から接続するときは、パスワードが必要です。

接続すると、次のような形のプロンプトが出ます。

```
postgres=#
```

プロンプトの既定の書式は `%/%R%x%# ` です。それぞれの意味は次のとおりです。

| 記号 | 意味 |
|---|---|
| `%/` | 接続している DB 名 |
| `%R` | 通常は `=` |
| `%x` | トランザクションの状態。トランザクションブロックの中では `*` になる |
| `%#` | スーパーユーザーなら `#`、それ以外なら `>` |

0-3 で作る学習用ロールで接続したときは、スーパーユーザーではないので `shop=>` になります。

終了するには `\q` を入力します。

## 2. SQL とメタコマンド

psql に入力するものには、次の 2 種類があります。

| 種類 | 見分け方 | 処理するもの | 終わり方 |
|---|---|---|---|
| SQL | 先頭が `\` でない | サーバー（PostgreSQL） | `;` まで入力した時点でサーバーに送られる。改行しただけでは送られない |
| メタコマンド | 先頭が `\` | psql 自身 | 1 行で完結する。`;` は不要 |

SQL は `;` で終わるまで送られないので、複数行に分けて書けます。`;` を付け忘れると、psql は続きの入力を待ちます。

## 3. よく使うメタコマンド

| コマンド | 表示するもの |
|---|---|
| `\conninfo` | 今の接続の情報（DB、ユーザー、スーパーユーザーかどうか など） |
| `\l` | DB の一覧 |
| `\du` | ロールの一覧 |
| `\dt` | テーブルの一覧 |
| `\d テーブル名` | テーブルの列・型・制約・インデックス |
| `\pset null '文字列'` | NULL の表示を、指定した文字列に変える |
| `\q` | psql を終了する |

### \conninfo の例

```
postgres=# \conninfo
```

実行結果:

```
           Connection Information
      Parameter       |        Value        
----------------------+---------------------
 Database             | postgres
 Client User          | postgres
 Socket Directory     | /var/run/postgresql
 Server Port          | 5432
 Options              | 
 Protocol Version     | 3.0
 Password Used        | false
 GSSAPI Authenticated | false
 Backend PID          | 133
 SSL Connection       | false
 Superuser            | on
 Hot Standby          | off
(12 rows)
```

- `Socket Directory` … TCP ではなく、コンテナ内の Unix ドメインソケットで接続していることを示す
- `Password Used` が `false` … コンテナ内からの接続にはパスワードを使っていない
- `Server Port` が `5432` … コンテナ内から見たポート。ホストに公開している 25432 番とは別のもの

### \l の例

```
                                                    List of databases
   Name    |  Owner   | Encoding | Locale Provider |  Collate   |   Ctype    | Locale | ICU Rules |   Access privileges   
-----------+----------+----------+-----------------+------------+------------+--------+-----------+-----------------------
 postgres  | postgres | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | 
 shop      | learner  | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | 
 template0 | postgres | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | =c/postgres          +
           |          |          |                 |            |            |        |           | postgres=CTc/postgres
 template1 | postgres | UTF8     | libc            | en_US.utf8 | en_US.utf8 |        |           | =c/postgres          +
           |          |          |                 |            |            |        |           | postgres=CTc/postgres
(4 rows)
```

これは 0-3 を終えた後の状態です。0-3 より前に実行した場合、`shop` はまだ表示されません。`Encoding` が `UTF8` なので、日本語のデータをそのまま扱えます。

## 4. NULL と空文字列を見分ける

psql の既定では、NULL は何も表示されません。空文字列 `''` と見た目が同じになります。

```sql
SELECT NULL AS a, '' AS b;
```

実行結果:

```
 a | b 
---+---
   | 
(1 row)
```

`\pset null` で、NULL の表示を変えられます。

```
\pset null '(null)'
SELECT NULL AS a, '' AS b;
```

実行結果:

```
Null display is "(null)".
   a    | b 
--------+---
 (null) | 
(1 row)
```

この設定は、その psql のセッションの間だけ有効です。この教材の `answers.md` では、NULL を含む実行結果を、`\pset null '(null)'` を設定した状態で取得しています。

## 5. 対話しないで実行する（-c / -f / -T）

1 つのコマンドを実行するだけなら、psql を対話的に起動する必要はありません。

```powershell
docker compose exec -T db psql -U postgres -c "SELECT version();"
```

| オプション | 意味 |
|---|---|
| `-T`（`docker compose exec` の） | TTY を割り当てない。対話しない 1 回きりの実行やスクリプトで使う |
| `-c "コマンド"`（psql の） | 指定したコマンドを実行して終了する。何回でも繰り返し指定できる |
| `-f ファイル`（psql の） | ファイルからコマンドを読み込み、処理し終えたら終了する。エラーメッセージに行番号が付く |

`-c` を使う場合、1 つの `-c` の中に SQL とメタコマンドを混ぜることはできません。混ぜたいときは `-c` を分けます。

```powershell
docker compose exec -T db psql -U postgres -c "\pset null '(null)'" -c "SELECT NULL AS a, '' AS b;"
```

`-f` は、0-3 で `reset.sql` を実行するときに使います。

## まとめ

- `docker compose exec db psql -U ユーザー [-d DB]` でコンテナ内の psql に接続する。コンテナ内からの接続にはパスワードが不要
- 先頭が `\` のものはメタコマンドで、psql 自身が処理する。SQL は `;` まで入力した時点でサーバーに送られる
- 一覧や定義は `\l` / `\du` / `\dt` / `\d`、接続先の確認は `\conninfo` で行う
- 既定では NULL は何も表示されないので、`\pset null` で見分けられるようにする
- 1 回きりの実行は `exec -T` と `psql -c` / `-f` の組み合わせで行う

## 参照した公式ドキュメント

- psql（PostgreSQL 18）: メタコマンド、`\conninfo` / `\l` / `\du` / `\dt` / `\d` / `\pset null` / `\q`、`-c` / `-f`、プロンプトの書式
  https://www.postgresql.org/docs/18/app-psql.html
- docker compose exec（TTY の割り当てと `-T`）
  https://docs.docker.com/reference/cli/docker/compose/exec/
- postgres イメージの README（コンテナ内からの接続にパスワードが不要であること）
  https://github.com/docker-library/docs/blob/master/postgres/README.md

【未確認】対話モードの psql の画面（プロンプトの表示など）は、この教材の作成時に実機で確認できていません。検証は `-T` を付けた非対話の実行だけで行ったためです。プロンプトの書式は、上記ドキュメントの記述にもとづいています。
