# 4-5 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

解答は、`BEGIN;` 〜 `ROLLBACK;` をまとめて psql で実行したものです。RETURNING の結果は、`UPDATE 1` などの件数の表示の前に表示されています。

## Q4-5-01 ★

```sql
BEGIN;
CREATE TABLE work_members (
    id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text
);
INSERT INTO work_members (name) VALUES ('山田')
RETURNING id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
 id 
----
  1
(1 row)

INSERT 0 1
ROLLBACK
```

- 採番された id（1）が返ります。トランザクションの中でテーブルを作っているので、何度実行しても 1 です（4-3）。

## Q4-5-02 ★

```sql
BEGIN;
CREATE TABLE work_members (
    id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text
);
INSERT INTO work_members (name) VALUES ('山田'), ('鈴木'), ('佐藤')
RETURNING id, name;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
 id | name 
----+------
  1 | 山田
  2 | 鈴木
  3 | 佐藤
(3 rows)

INSERT 0 3
ROLLBACK
```

- 追加したすべての行が、1 行ずつ返ります。

## Q4-5-03 ★

```sql
BEGIN;
UPDATE products SET price = price + 10 WHERE id = 23
RETURNING id, name, price;
ROLLBACK;
```

実行結果:

```
BEGIN
 id |           name           | price 
----+--------------------------+-------
 23 | 果汁100%オレンジジュース |   190
(1 row)

UPDATE 1
ROLLBACK
```

- UPDATE の RETURNING は、更新した後の値を返します（公式ドキュメント「Returning Data from Modified Rows」）。

## Q4-5-04 ★

```sql
BEGIN;
DELETE FROM order_items WHERE order_id = 60
RETURNING *;
ROLLBACK;
```

実行結果:

```
BEGIN
 order_id | line_no | product_id | quantity | unit_price 
----------+---------+------------+----------+------------
       60 |       1 |          7 |        2 |       7980
(1 row)

DELETE 1
ROLLBACK
```

- `RETURNING *` は、削除した行のすべての列を返します。

## Q4-5-05 ★

```sql
BEGIN;
UPDATE products SET price = 100 WHERE id = 999
RETURNING id, price;
ROLLBACK;
```

実行結果:

```
BEGIN
 id | price 
----+-------
(0 rows)

UPDATE 0
ROLLBACK
```

- 条件に合う行がないので、何も更新されず（`UPDATE 0`）、RETURNING も 0 行です。エラーにはなりません。

## Q4-5-06 ★★

```sql
BEGIN;
UPDATE products SET price = round(price * 1.1)
WHERE category_id = 9
RETURNING name, old.price AS 改定前, new.price AS 改定後, new.price - old.price AS 差額;
ROLLBACK;
```

実行結果:

```
BEGIN
           name            | 改定前 | 改定後 | 差額 
---------------------------+--------+--------+------
 果汁100%オレンジジュース  |    180 |    198 |   18
 緑茶 500ml                |    150 |    165 |   15
 ドリップコーヒー 10袋     |    980 |   1078 |   98
 ミネラルウォーター 2L 6本 |   1080 |   1188 |  108
 エナジードリンク 250ml    |    220 |    242 |   22
 炭酸水 500ml 24本         |   2380 |   2618 |  238
(6 rows)

UPDATE 6
ROLLBACK
```

- PostgreSQL 18 の `old.列` と `new.列` で、更新の前と後の値を 1 文で受け取っています（公式ドキュメント「Returning Data from Modified Rows」）。
- `round(price * 1.1)` の結果は numeric ですが、price（integer）に入れるときに integer に変換されます（4-4 の Q4-4-10）。

## Q4-5-07 ★★

```sql
BEGIN;
DELETE FROM order_items WHERE order_id = 60
RETURNING order_id, line_no, old.quantity AS old_quantity, new.quantity AS new_quantity;
ROLLBACK;
```

実行結果:

```
BEGIN
 order_id | line_no | old_quantity | new_quantity 
----------+---------+--------------+--------------
       60 |       1 |            2 |       (null)
(1 row)

DELETE 1
ROLLBACK
```

- DELETE では、削除した後の行はないので、new の値は NULL になります（公式ドキュメント「Returning Data from Modified Rows」）。
- DELETE の RETURNING の既定は、削除した行（old と同じ）です。

## Q4-5-08 ★★

```sql
BEGIN;
INSERT INTO months (month) VALUES ('2026-07-01')
RETURNING old.month AS old_month, new.month AS new_month;
ROLLBACK;
```

実行結果:

```
BEGIN
 old_month | new_month  
-----------+------------
 (null)    | 2026-07-01
(1 row)

INSERT 0 1
ROLLBACK
```

- INSERT では、追加する前の行はないので、old の値は NULL になります（公式ドキュメント「Returning Data from Modified Rows」）。
- INSERT に ON CONFLICT DO UPDATE を付けた場合は、衝突した行について old の値が NULL でなくなります（同上。4-6 で扱います）。

## Q4-5-09 ★★

```sql
BEGIN;
UPDATE products SET price = round(price * 1.1)
WHERE category_id = 9
RETURNING WITH (OLD AS 前, NEW AS 後)
          name, 前.price AS 改定前, 後.price AS 改定後, 後.price - 前.price AS 差額;
ROLLBACK;
```

実行結果:

```
BEGIN
           name            | 改定前 | 改定後 | 差額 
---------------------------+--------+--------+------
 果汁100%オレンジジュース  |    180 |    198 |   18
 緑茶 500ml                |    150 |    165 |   15
 ドリップコーヒー 10袋     |    980 |   1078 |   98
 ミネラルウォーター 2L 6本 |   1080 |   1188 |  108
 エナジードリンク 250ml    |    220 |    242 |   22
 炭酸水 500ml 24本         |   2380 |   2618 |  238
(6 rows)

UPDATE 6
ROLLBACK
```

- 別名を付けると、old と new という名前は使えなくなり、付けた別名で参照します（公式ドキュメント「INSERT」の output_alias）。

## Q4-5-10 ★★

```sql
BEGIN;
UPDATE products SET stock = stock - 3 WHERE id = 7
RETURNING name, stock,
          CASE WHEN stock < 5 THEN '要発注' ELSE '十分' END AS 状態;
ROLLBACK;
```

実行結果:

```
BEGIN
       name        | stock |  状態  
-------------------+-------+--------
 トラックボール TB |     2 | 要発注
(1 row)

UPDATE 1
ROLLBACK
```

- RETURNING には、SELECT の出力の列と同じように、式や CASE も書けます（公式ドキュメント「Returning Data from Modified Rows」）。
- RETURNING の stock は、更新した後の値（5 − 3 = 2）です。

## Q4-5-11 ★★★

RETURNING に WHERE は書けません（INSERT の構文で、RETURNING の後に書けるのは出力の式だけです）。RETURNING は、追加したすべての行を返します。

```sql
BEGIN;
CREATE TABLE work_monthly_orders (month date PRIMARY KEY, orders integer NOT NULL);
INSERT INTO work_monthly_orders (month, orders)
SELECT date_trunc('month', ordered_at)::date, count(*)
FROM orders
WHERE ordered_at >= '2026-01-01'
GROUP BY date_trunc('month', ordered_at)::date
RETURNING month, orders, CASE WHEN orders >= 5 THEN '5件以上' END AS 印;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
   month    | orders |   印    
------------+--------+---------
 2026-06-01 |      6 | 5件以上
 2026-03-01 |      3 | (null)
 2026-05-01 |      5 | 5件以上
 2026-04-01 |      4 | (null)
 2026-02-01 |      4 | (null)
 2026-01-01 |      3 | (null)
(6 rows)

INSERT 0 6
ROLLBACK
```

- RETURNING の中の CASE で印を付けることはできますが、行を絞ることはできません。
- 返ってきた行をさらに絞るには、INSERT ... RETURNING を WITH 句（CTE）に入れて、外側の SELECT で WHERE を書きます。WITH 句には、RETURNING 付きの INSERT・UPDATE・DELETE を書けます（公式ドキュメント「WITH Queries」の Data-Modifying Statements in WITH）。CTE は Phase 7 で扱います。

## Q4-5-12 ★★★

```sql
BEGIN;
UPDATE products SET stock = stock - 2
WHERE id = 7 AND stock >= 2
RETURNING id, old.stock AS 変更前, new.stock AS 変更後;
ROLLBACK;
```

実行結果:

```
BEGIN
 id | 変更前 | 変更後 
----+--------+--------
  7 |      5 |      3
(1 row)

UPDATE 1
ROLLBACK
```

```sql
BEGIN;
UPDATE products SET stock = stock - 2
WHERE id = 3 AND stock >= 2
RETURNING id, old.stock AS 変更前, new.stock AS 変更後;
ROLLBACK;
```

実行結果:

```
BEGIN
 id | 変更前 | 変更後 
----+--------+--------
(0 rows)

UPDATE 0
ROLLBACK
```

- 商品 7 は在庫が足りるので、1 行が返ります（5 → 3）。
- 商品 3 は在庫が足りないので、条件 `stock >= 2` に合わず、0 行が返ります（`UPDATE 0`）。
- アプリは、返ってきた行が 1 行なら「在庫を確保できた」、0 行なら「在庫不足」と判定できます。事前に SELECT で在庫を確かめてから UPDATE するより、1 文で済みます。
- 事前に SELECT してから UPDATE する方法では、SELECT と UPDATE の間にほかの利用者が在庫を減らすと、在庫がマイナスになる（CHECK があればエラーになる）ことがあります。同時に実行される場合の考え方は Phase 6 で扱います。
