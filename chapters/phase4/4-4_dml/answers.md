# 4-4 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

解答は、`BEGIN;` 〜 `ROLLBACK;` をまとめて psql で実行したものです。A5M2 では、1 文ずつ実行してください。

## Q4-4-01 ★

```sql
BEGIN;
INSERT INTO months (month) VALUES ('2026-07-01');
SELECT count(*) FROM months;
ROLLBACK;
```

実行結果:

```
BEGIN
INSERT 0 1
 count 
-------
    19
(1 row)

ROLLBACK
```

- `INSERT 0 1` は、1 行を追加したという psql の表示です（最初の 0 は、今は使われていない値です）。

## Q4-4-02 ★

```sql
BEGIN;
INSERT INTO months (month) VALUES ('2026-07-01'), ('2026-08-01'), ('2026-09-01');
SELECT month FROM months WHERE month >= '2026-06-01' ORDER BY month;
ROLLBACK;
```

実行結果:

```
BEGIN
INSERT 0 3
   month    
------------
 2026-06-01
 2026-07-01
 2026-08-01
 2026-09-01
(4 rows)

ROLLBACK
```

- 複数行を 1 つの INSERT で追加できます（公式ドキュメント「Inserting Data」）。
- 3 行のうち 1 行でも制約に違反すると（たとえば既にある月を含めると）、INSERT 全体がエラーになり、1 行も追加されません。

## Q4-4-03 ★

```sql
BEGIN;
INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price)
VALUES (60, 2, 3, 1, 12800);
SELECT * FROM order_items WHERE order_id = 60 ORDER BY line_no;
ROLLBACK;
```

実行結果:

```
BEGIN
INSERT 0 1
 order_id | line_no | product_id | quantity | unit_price 
----------+---------+------------+----------+------------
       60 |       1 |          7 |        2 |       7980
       60 |       2 |          3 |        1 |      12800
(2 rows)

ROLLBACK
```

- 列の一覧を書いているので、VALUES の値がどの列に入るかが明確です。
- order_id（60）と product_id（3）は、外部キーの参照先に存在する値です。存在しない値を指定するとエラーになります（4-2）。

## Q4-4-04 ★

```sql
SELECT id, stock FROM products WHERE id = 30;
```

実行結果:

```
 id | stock 
----+-------
 30 |    35
(1 row)
```

```sql
BEGIN;
UPDATE products SET stock = 50 WHERE id = 30;
SELECT id, stock FROM products WHERE id = 30;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 1
 id | stock 
----+-------
 30 |    50
(1 row)

ROLLBACK
```

## Q4-4-05 ★

```sql
BEGIN;
UPDATE products SET price = price + 10 WHERE id = 23;
SELECT id, name, price FROM products WHERE id = 23;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 1
 id |           name           | price 
----+--------------------------+-------
 23 | 果汁100%オレンジジュース |   190
(1 row)

ROLLBACK
```

- SET の右辺の `price` は、更新する前の値です（公式ドキュメント「Updating Data」）。180 円が 190 円になります。

## Q4-4-06 ★

```sql
SELECT count(*) FROM order_items WHERE order_id = 60;
```

実行結果:

```
 count 
-------
     1
(1 row)
```

```sql
BEGIN;
DELETE FROM order_items WHERE order_id = 60;
SELECT count(*) FROM order_items WHERE order_id = 60;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 1
 count 
-------
     0
(1 row)

ROLLBACK
```

- 事前の件数（1）と、`DELETE 1` の件数が一致しています。

## Q4-4-07 ★★

```sql
SELECT count(*)
FROM order_items
WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled');
```

実行結果:

```
 count 
-------
    17
(1 row)
```

```sql
BEGIN;
DELETE FROM order_items
WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled');
SELECT count(*) FROM order_items;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 17
 count 
-------
   129
(1 row)

ROLLBACK
```

```sql
BEGIN;
DELETE FROM order_items AS oi
USING orders AS o
WHERE o.id = oi.order_id
  AND o.status = 'cancelled';
SELECT count(*) FROM order_items;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 17
 count 
-------
   129
(1 row)

ROLLBACK
```

- どちらも 17 行を削除し、146 行が 129 行になります。
- 削除の前の SELECT は、DELETE と同じ条件にします。サブクエリの形なら、`DELETE FROM` を `SELECT count(*) FROM` に置き換えるだけで確かめられます。
- USING は PostgreSQL の拡張です（公式ドキュメント「DELETE」の Compatibility）。

## Q4-4-08 ★★

```sql
BEGIN;
UPDATE orders
SET status = 'shipped', shipped_at = '2026-07-01 10:00+09'
WHERE id = 60;
SELECT id, status, shipped_at FROM orders WHERE id = 60;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 1
 id | status  |       shipped_at       
----+---------+------------------------
 60 | shipped | 2026-07-01 10:00:00+09
(1 row)

ROLLBACK
```

- SET に `列 = 式` をカンマで並べると、複数の列を 1 文で更新できます。
- 時刻に `+09` を付けているので、セッションのタイムゾーンに関係なく、日本時間の 10 時として保存されます（4-1）。

## Q4-4-09 ★★

```sql
SELECT oi.line_no, oi.product_id, oi.unit_price, p.price
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 3;
```

実行結果:

```
 line_no | product_id | unit_price | price 
---------+------------+------------+-------
       1 |          1 |      22800 | 24800
(1 row)
```

```sql
BEGIN;
UPDATE order_items AS oi
SET unit_price = p.price
FROM products AS p
WHERE p.id = oi.product_id
  AND oi.order_id = 3;
SELECT oi.line_no, oi.product_id, oi.unit_price
FROM order_items AS oi
WHERE oi.order_id = 3;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 1
 line_no | product_id | unit_price 
---------+------------+------------
       1 |          1 |      24800
(1 row)

ROLLBACK
```

- FROM に products を書き、WHERE で結合の条件（`p.id = oi.product_id`）と、更新する行の条件（`oi.order_id = 3`）を書きます。
- 明細 1 行に対して、結合される商品は主キーで 1 行に決まるので、どの値で更新されるかが明確です（Q4-4-15 と比べてください）。
- 別解: 相関サブクエリ（3-4）でも書けます。`SET unit_price = (SELECT p.price FROM products AS p WHERE p.id = order_items.product_id)`。

## Q4-4-10 ★★

```sql
BEGIN;
CREATE TABLE work_monthly_orders (
    month  date PRIMARY KEY,
    orders integer NOT NULL
);
INSERT INTO work_monthly_orders (month, orders)
SELECT date_trunc('month', ordered_at)::date, count(*)
FROM orders
WHERE ordered_at >= '2026-01-01'
GROUP BY date_trunc('month', ordered_at)::date;
SELECT * FROM work_monthly_orders ORDER BY month;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 6
   month    | orders 
------------+--------
 2026-01-01 |      3
 2026-02-01 |      4
 2026-03-01 |      3
 2026-04-01 |      4
 2026-05-01 |      5
 2026-06-01 |      6
(6 rows)

ROLLBACK
```

- `count(*)` は bigint ですが、orders 列（integer）に入れるときに integer に変換されます。列に値を入れるときは、型が一致しなければ、代入のための型変換（assignment cast）で列の型に変換されます（公式ドキュメント「Value Storage」）。bigint から integer への変換ができることは、上の実行結果で確かめています。

## Q4-4-11 ★★

```sql
BEGIN;
UPDATE products SET price = 200;
SELECT count(*) AS 商品数, count(DISTINCT price) AS 価格の種類, min(price), max(price) FROM products;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 30
 商品数 | 価格の種類 | min | max 
--------+------------+-----+-----
     30 |          1 | 200 | 200
(1 row)

ROLLBACK
```

- `UPDATE 30` と表示され、30 商品すべての価格が 200 になっています。WHERE がない UPDATE は、テーブルのすべての行を更新します（公式ドキュメント「Updating Data」）。
- `BEGIN;` の中なので、ROLLBACK で元に戻ります。`BEGIN;` がなければ、A5M2 ではこの時点で確定してしまいます（0-4）。
- 表示された件数（30）が、想定した件数（1）と違うことに気付いたら、COMMIT せずに ROLLBACK します。これが README の 1 節の手順の目的です。

## Q4-4-12 ★★

```sql
BEGIN;
DELETE FROM order_items WHERE order_id = 60;
DELETE FROM orders WHERE id = 60;
SELECT count(*) AS 注文, (SELECT count(*) FROM order_items) AS 明細 FROM orders;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 1
DELETE 1
 注文 | 明細 
------+------
   59 |  145
(1 row)

ROLLBACK
```

- 注文 60 は、明細（order_items）から参照されています。先に明細を削除し、次に注文を削除します（README の 5 節）。
- 順序を逆にすると、注文の DELETE が外部キーの違反でエラーになります。

## Q4-4-13 ★★★

```sql
SELECT (SELECT count(*) FROM order_items
        WHERE order_id IN (SELECT id FROM orders WHERE customer_id = 16)) AS 明細,
       (SELECT count(*) FROM orders WHERE customer_id = 16) AS 注文,
       (SELECT count(*) FROM customers WHERE referrer_id = 16) AS 紹介した顧客;
```

実行結果:

```
 明細 | 注文 | 紹介した顧客 
------+------+--------------
    2 |    2 |            0
(1 row)
```

```sql
BEGIN;
DELETE FROM order_items
WHERE order_id IN (SELECT id FROM orders WHERE customer_id = 16);
DELETE FROM orders WHERE customer_id = 16;
DELETE FROM customers WHERE id = 16;
SELECT count(*) FROM customers;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 2
DELETE 2
DELETE 1
 count 
-------
    19
(1 row)

ROLLBACK
```

- 参照の向きは「明細 → 注文 → 顧客」なので、明細、注文、顧客の順に削除します。
- 顧客は、ほかの顧客の referrer_id からも参照されることがあります。事前の確認で、顧客 16 を紹介者にしている顧客がいない（0 人）ことを確かめています。いれば、その顧客の referrer_id を先に NULL にするなどの対応が必要です。

## Q4-4-14 ★★★

```sql
BEGIN;
UPDATE products AS p
SET stock = p.stock - t.数量
FROM (SELECT oi.product_id, sum(oi.quantity) AS 数量
      FROM order_items AS oi
      JOIN orders AS o ON o.id = oi.order_id
      WHERE o.status = 'pending'
      GROUP BY oi.product_id) AS t
WHERE t.product_id = p.id;
ROLLBACK;
```

実行結果:

```
BEGIN
ERROR:  new row for relation "products" violates check constraint "products_stock_check"
DETAIL:  Failing row contains (3, 3, テンキーレスキーボード T3, 12800, -1, 2025-02-01, null).
ROLLBACK
```

- 在庫が 0 の商品 3（未出荷の数量 1）の在庫が -1 になり、`CHECK (stock >= 0)` に違反してエラーになります。
- 1 つの UPDATE は、全体が成功するか、全体が失敗するかのどちらかです。エラーになった商品以外の行も、1 行も更新されていません。
- FROM 句のサブクエリで、商品ごとの未出荷の数量を先に集計しています。集計せずに明細と直接結合すると、1 つの商品に複数の明細が結合され、Q4-4-15 と同じ問題が起きます。

在庫が足りない商品は 0 にする形:

```sql
BEGIN;
UPDATE products AS p
SET stock = CASE WHEN p.stock >= t.数量 THEN p.stock - t.数量 ELSE 0 END
FROM (SELECT oi.product_id, sum(oi.quantity) AS 数量
      FROM order_items AS oi
      JOIN orders AS o ON o.id = oi.order_id
      WHERE o.status = 'pending'
      GROUP BY oi.product_id) AS t
WHERE t.product_id = p.id;
SELECT id, stock FROM products WHERE id IN (2, 3, 7, 11, 25) ORDER BY id;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 11
 id | stock 
----+-------
  2 |    27
  3 |     0
  7 |     3
 11 |     0
 25 |    71
(5 rows)

ROLLBACK
```

- 11 商品が更新されます。在庫 0 の商品 3 と 11 は、0 のままです。
- 実際の業務なら、在庫が足りない注文を 0 にして済ませてよいかは、業務の規則で決めることです。

## Q4-4-15 ★★★

```sql
SELECT oi.product_id,
       count(*) AS 結合される明細,
       count(DISTINCT oi.unit_price) AS 単価の種類
FROM products AS p
JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY oi.product_id
HAVING count(DISTINCT oi.unit_price) > 1
ORDER BY oi.product_id;
```

実行結果:

```
 product_id | 結合される明細 | 単価の種類 
------------+----------------+------------
          1 |              7 |          2
         17 |              5 |          2
         24 |              7 |          2
(3 rows)
```

- 商品 1 つに、明細が何行も結合されます。上の結果の 3 商品は、結合される明細の単価が 2 種類あります。
- UPDATE ... FROM で、更新する 1 行に相手の行が複数結合される場合、どの行の値で更新されるかは予測できません（公式ドキュメント「UPDATE」）。これらの商品は、実行するたびに違う価格になる可能性があります。
- エラーにならないので、気付きにくい誤りです。更新に使う値が 1 行に決まるように、集計（Q4-4-14 のサブクエリ）や条件で絞ってから結合します。
