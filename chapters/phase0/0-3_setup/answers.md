# 0-3 解答・解説

ここに載せた実行結果は、この教材の作成環境（PostgreSQL 18.6）で実際に実行したものです。

learner で shop に接続するコマンドは次のとおりです。

```powershell
docker compose exec db psql -U learner -d shop
```

## Q0-3-01 ★ ロールの属性と DB の設定

```
\du
```

実行結果:

```
                             List of roles
 Role name |                         Attributes                         
-----------+------------------------------------------------------------
 learner   | 
 postgres  | Superuser, Create role, Create DB, Replication, Bypass RLS
```

**解説**

- learner の `Attributes` は空欄です。`postgres` にある `Superuser`・`Create role`・`Create DB`・`Replication`・`Bypass RLS` が、learner には 1 つも付いていません。
- `CREATE ROLE learner LOGIN` で指定したのは `LOGIN` だけです。それ以外の属性は既定値（`NOSUPERUSER`、`NOCREATEDB`、`NOCREATEROLE` など）になっています。
- `\du` の `Attributes` 欄には、ログインできることは表示されていません。表示されるのは、ログインできない場合のほうです。`LOGIN` を付けずに作ったロールは、次のように表示されます（作成環境で確認用のロールを作って確かめ、確認後に削除しました）。

  ```
         List of roles
    Role name  |  Attributes  
  -------------+--------------
   tmp_nologin | Cannot login
  ```

learner で shop に接続して、DB の設定を確認します。

```
\drds
SHOW TimeZone;
```

実行結果:

```
           List of settings
 Role | Database |      Settings       
------+----------+---------------------
      | shop     | TimeZone=Asia/Tokyo
(1 row)

  TimeZone  
------------
 Asia/Tokyo
(1 row)
```

**解説（DB の設定）**

- `\drds` は、ロールや DB ごとに設定された既定値を一覧で表示します。`Role` が空欄で `Database` が `shop` の行は、「どのロールで接続しても、shop に接続したときに効く設定」を表しています。
- `SHOW TimeZone` が `Etc/UTC` のままのときは、次の 2 つを確認してください。
  - `ALTER DATABASE` より前に始めたセッションで確認していないか（設定が効くのは、その後に始めたセッションから）
  - shop 以外の DB（`postgres` など）に接続していないか

## Q0-3-02 ★ 件数の確認

```sql
SELECT count(*) FROM customers;
SELECT count(*) FROM categories;
SELECT count(*) FROM products;
SELECT count(*) FROM orders;
SELECT count(*) FROM order_items;
```

実行結果（1 つ目。残りも同じ形で 10 / 30 / 60 / 146 が表示される）:

```
 count 
-------
    20
(1 row)
```

**別解**: 1 つの SQL でまとめて表示する（UNION ALL は 3-6 で扱います）

```sql
SELECT 'customers' AS table_name, count(*) FROM customers
UNION ALL SELECT 'categories', count(*) FROM categories
UNION ALL SELECT 'products', count(*) FROM products
UNION ALL SELECT 'orders', count(*) FROM orders
UNION ALL SELECT 'order_items', count(*) FROM order_items;
```

実行結果:

```
 table_name  | count 
-------------+-------
 customers   |    20
 categories  |    10
 products    |    30
 orders      |    60
 order_items |   146
(5 rows)
```

**解説**

- 件数が 0 のときや、`relation "customers" does not exist` というエラーになるときは、`reset.sql` がまだ実行されていないか、別の DB に接続しています。
- 接続先は `\conninfo` で確認してください。`-d shop` を付け忘れていないかも見てください。

## Q0-3-03 ★★ 権限がない操作

```sql
CREATE DATABASE test_db;
CREATE ROLE test_role;
```

実行結果:

```
ERROR:  permission denied to create database
ERROR:  permission denied to create role
DETAIL:  Only roles with the CREATEROLE attribute may create roles.
```

**解説**

- DB を作れるのは、スーパーユーザーか、`CREATEDB` 属性を持つロールだけです。learner は `NOCREATEDB`（既定値）なので、`CREATE DATABASE` は拒否されます。
- ロールを作るには、`CREATEROLE` 属性が必要です。エラーの `DETAIL` にも、そのことが書かれています。learner は `NOCREATEROLE`（既定値）です。
- 学習中にこうした操作を誤って実行しても、実行されずに済みます。これが、スーパーユーザーで学習しない理由の 1 つです。

## Q0-3-04 ★★ reset.sql による復元

```sql
UPDATE customers SET name = '変更テスト' WHERE id = 1;
SELECT id, name FROM customers WHERE id = 1;
```

実行結果:

```
UPDATE 1
 id |    name    
----+------------
  1 | 変更テスト
(1 row)
```

psql を終了（`\q`）してから、PowerShell で次を実行します。

```powershell
docker compose exec -T db psql -U learner -d shop -f /sql/reset.sql
```

実行結果（最後の部分）:

```
INSERT 0 146
 setval 
--------
     20
(1 row)
...（setval が残り 3 回続く）
COMMIT
```

もう一度 learner で接続して確認します。

```sql
SELECT id, name FROM customers WHERE id = 1;
```

実行結果:

```
 id |   name    
----+-----------
  1 | 山田 太郎
(1 row)
```

**解説**

- `reset.sql` は 5 つのテーブルを削除して作り直し、`seed.sql` のデータを投入し直します。そのため、それまでの変更はすべて失われます。
- psql に接続したままなら、`\i /sql/reset.sql` でも同じことができます（`answers.sql` ではこの方法で実行しています）。
- 最後に `COMMIT` が表示されていれば成功です。エラーで止まった場合は、変更は何も反映されていません。本文 9 節の「reset.sql が消さないもの、失敗する場合」を参照してください。

## Q0-3-05 ★★ テーブル定義を読む

```
\d orders
```

実行結果:

```
                                    Table "public.orders"
   Column    |           Type           | Collation | Nullable |           Default            
-------------+--------------------------+-----------+----------+------------------------------
 id          | bigint                   |           | not null | generated always as identity
 customer_id | bigint                   |           | not null | 
 ordered_at  | timestamp with time zone |           | not null | 
 status      | text                     |           | not null | 
 shipped_at  | timestamp with time zone |           |          | 
Indexes:
    "orders_pkey" PRIMARY KEY, btree (id)
Check constraints:
    "orders_status_check" CHECK (status = ANY (ARRAY['pending'::text, 'shipped'::text, 'delivered'::text, 'cancelled'::text]))
Foreign-key constraints:
    "orders_customer_id_fkey" FOREIGN KEY (customer_id) REFERENCES customers(id)
Referenced by:
    TABLE "order_items" CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(id)
```

**解答**

1. 主キーは `id`
   - `Indexes` の `"orders_pkey" PRIMARY KEY, btree (id)` から読み取れます。
   - `Default` 欄が `generated always as identity` なので、自動採番の列です。
2. status に入れられる値は `'pending'`・`'shipped'`・`'delivered'`・`'cancelled'` の 4 つ
   - `Check constraints` から読み取れます。
   - `schema.sql` では `CHECK (status IN (...))` と書いていますが、PostgreSQL は `= ANY (ARRAY[...])` という形に直して表示します。
3. orders が参照しているのは `customers`
   - `Foreign-key constraints` から読み取れます。`customer_id` が `customers(id)` を参照しています。
4. orders を参照しているのは `order_items`
   - `Referenced by` から読み取れます。`order_items.order_id` が orders を参照しています。

**補足**

- `Nullable` が空欄の列は、NULL を入れられます。orders では `shipped_at` だけが該当し、未出荷の注文は NULL になります。
- 型の `timestamp with time zone` は、`schema.sql` で `timestamptz` と書いた型の正式名です（1-5 で扱います）。
