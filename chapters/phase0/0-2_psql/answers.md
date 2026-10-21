# 0-2 解答・解説

ここに載せた実行結果は、この教材の作成環境（PostgreSQL 18.6）で実際に実行したものです。`Backend PID` などは、環境や実行のたびに変わります。

## Q0-2-01 ★ 接続先の確認

```
docker compose exec db psql -U postgres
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

**解説**

- 確認する 3 点は次のとおりです。
  - DB: `Database` が `postgres`
  - ユーザー: `Client User` が `postgres`
  - スーパーユーザーかどうか: `Superuser` が `on`
- パスワードを使ったかどうかは、`Password Used` で判断できます。ここでは `false` です。コンテナ内の Unix ドメインソケット（`Socket Directory`）からの接続は trust 認証なので、パスワードを使いません。
- `-d` を付けていないので、ユーザー名と同じ名前の DB `postgres` に接続しています。

## Q0-2-02 ★ DB とロールの一覧

```
postgres=# \l
postgres=# \du
```

実行結果（`\l`。0-3 を終えた後の状態）:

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

実行結果（`\du`。0-3 を終えた後の状態）:

```
                             List of roles
 Role name |                         Attributes                         
-----------+------------------------------------------------------------
 learner   | 
 postgres  | Superuser, Create role, Create DB, Replication, Bypass RLS
```

**解説**

- DB `postgres` の Encoding は `UTF8` です。
- ロール `postgres` の属性は、`Superuser, Create role, Create DB, Replication, Bypass RLS` です。公式イメージが初期化のときに作るスーパーユーザーです。
- 0-3 より前に実行した場合、`shop` と `learner` はまだ表示されません。

## Q0-2-03 ★ NULL と空文字列

```
postgres=# SELECT NULL AS a, '' AS b;
postgres=# \pset null '(null)'
postgres=# SELECT NULL AS a, '' AS b;
```

実行結果（設定前）:

```
 a | b 
---+---
   | 
(1 row)
```

実行結果（設定後）:

```
Null display is "(null)".
   a    | b 
--------+---
 (null) | 
(1 row)
```

**解説**

- 設定前は、NULL の `a` も空文字列の `b` も、何も表示されません。
- 困るのは、画面を見ただけでは「値がない（NULL）」のか「長さ 0 の文字列がある」のかを区別できないことです。この 2 つは SQL の上では別物で、`WHERE b = ''` や `IS NULL` の結果も違います（1-3 で扱います）。
- `\pset null` は psql の表示を変えるだけです。データ自体は変わりません。

## Q0-2-04 ★★ 対話しない実行

```powershell
docker compose exec -T db psql -U postgres -c "\pset null '(null)'" -c "SELECT NULL AS a, '' AS b;"
```

実行結果:

```
Null display is "(null)".
   a    | b 
--------+---
 (null) | 
(1 row)
```

**解説**

- `docker compose exec` の `-T` は、TTY を割り当てないオプションです。対話しない実行では付けておきます。
- psql の `-c` は、何回でも繰り返し指定できて、指定した順に実行されます。
- 1 つの `-c` の中に、メタコマンドと SQL を混ぜることはできません。`-c "\pset null '(null)' SELECT ..."` のようにまとめず、`-c` を 2 つに分けます。

**よくある誤り**

- `-c` を 2 回実行するつもりで、psql を 2 回起動してしまう。

  ```powershell
  docker compose exec -T db psql -U postgres -c "\pset null '(null)'"
  docker compose exec -T db psql -U postgres -c "SELECT NULL AS a, '' AS b;"
  ```

  この書き方では、`\pset` の設定が 2 回目の psql には引き継がれません。`\pset` の設定は、その psql のセッションの間だけ有効だからです。

  実行結果（2 つ目のコマンド）:

  ```
   a | b 
  ---+---
     | 
  (1 row)
  ```
