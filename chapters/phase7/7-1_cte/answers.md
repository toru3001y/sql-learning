# 7-1 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q7-1-01 ★

```sql
WITH order_totals AS (
    SELECT order_id, sum(quantity * unit_price) AS 合計金額
    FROM order_items
    GROUP BY order_id
)
SELECT order_id, 合計金額
FROM order_totals
WHERE 合計金額 >= 30000
ORDER BY 合計金額 DESC;
```

実行結果:

```
 order_id | 合計金額 
----------+----------
       32 |    61440
       36 |    44180
       22 |    43580
       43 |    37960
       30 |    36480
       51 |    33460
       26 |    32400
       29 |    32160
        8 |    30400
(9 rows)
```

- 2-2 の Q2-2-20 は HAVING で絞りました。CTE では、集計した結果をいったん表にしてから、外側の WHERE で絞れます。

## Q7-1-02 ★

```sql
WITH customer_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT c.name, t.購入金額
FROM customer_totals AS t
JOIN customers AS c ON c.id = t.customer_id
ORDER BY t.購入金額 DESC
LIMIT 5;
```

実行結果:

```
    name     | 購入金額 
-------------+----------
 林 結衣     |   174340
 山田 太郎   |   102040
 山本 真理   |    99560
 伊藤 さくら |    83440
 吉田 拓海   |    61700
(5 rows)
```

- 集計（CTE）と、名前を付けるための結合（外側）を分けています。顧客名でグループ化しなくて済むので、同姓同名の顧客が合算される心配もありません（3-1 の Q3-1-12）。

## Q7-1-03 ★

```sql
WITH monthly AS (
    SELECT date_trunc('month', ordered_at)::date AS 月, count(*) AS 件数
    FROM orders
    GROUP BY date_trunc('month', ordered_at)::date
)
SELECT 月, 件数
FROM monthly
WHERE 件数 >= 4
ORDER BY 月;
```

実行結果:

```
     月     | 件数 
------------+------
 2025-10-01 |    4
 2025-12-01 |    4
 2026-02-01 |    4
 2026-04-01 |    4
 2026-05-01 |    5
 2026-06-01 |    6
(6 rows)
```

## Q7-1-04 ★

```sql
WITH store_sales AS (
    SELECT store, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY store
)
SELECT store, 売上金額
FROM store_sales
WHERE 売上金額 > (SELECT avg(売上金額) FROM store_sales)
ORDER BY 売上金額 DESC;
```

実行結果:

```
   store    | 売上金額 
------------+----------
 オンライン |    43374
 梅田店     |    37394
 渋谷店     |    36678
(3 rows)
```

- store_sales を、外側の FROM とスカラーサブクエリの 2 か所で参照しています（README の 3 節）。

## Q7-1-05 ★

```sql
WITH monthly (月, 件数) AS (
    SELECT date_trunc('month', ordered_at)::date, count(*)
    FROM orders
    GROUP BY 1
)
SELECT 月, 件数
FROM monthly
WHERE 件数 >= 4
ORDER BY 月;
```

実行結果:

```
     月     | 件数 
------------+------
 2025-10-01 |    4
 2025-12-01 |    4
 2026-02-01 |    4
 2026-04-01 |    4
 2026-05-01 |    5
 2026-06-01 |    6
(6 rows)
```

- CTE の名前の後に列名を並べると、中の SELECT で別名を付けなくても、その名前で参照できます（公式ドキュメント「SELECT」の WITH Clause）。

## Q7-1-06 ★

```sql
WITH sold AS (
    SELECT DISTINCT product_id FROM order_items
)
SELECT p.id, p.name
FROM products AS p
LEFT JOIN sold AS s ON s.product_id = p.id
WHERE s.product_id IS NULL
ORDER BY p.id;
```

実行結果:

```
 id |           name           
----+--------------------------
 15 | Web カメラ HD
 22 | Web API 設計
 29 | アルゴリズム図鑑
 30 | キーボード用パームレスト
(4 rows)
```

- CTE の結果も、テーブルと同じように外部結合できます（3-2）。
- 別解: `WHERE p.id NOT IN (SELECT product_id FROM sold)`（product_id は NOT NULL なので、3-5 の NOT IN の問題は起きません）。

## Q7-1-07 ★

```sql
WITH daily AS (
    SELECT sold_on, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY sold_on
)
SELECT sold_on, 売上金額
FROM daily
WHERE 売上金額 = (SELECT max(売上金額) FROM daily);
```

実行結果:

```
  sold_on   | 売上金額 
------------+----------
 2026-04-25 |     8080
(1 row)
```

## Q7-1-08 ★

```sql
WITH order_counts AS (
    SELECT customer_id, count(*) AS 注文回数
    FROM orders
    GROUP BY customer_id
),
purchase_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT c.customer_id, c.注文回数, p.購入金額
FROM order_counts AS c
LEFT JOIN purchase_totals AS p ON p.customer_id = c.customer_id
ORDER BY c.customer_id;
```

実行結果:

```
 customer_id | 注文回数 | 購入金額 
-------------+----------+----------
           1 |        6 |   102040
           2 |        5 |    61540
           3 |        3 |    54800
           4 |        4 |    42920
           5 |        2 |    10600
           6 |        4 |    83440
           7 |        3 |    27660
           8 |        5 |    34420
           9 |        1 |    44180
          10 |        4 |    31040
          11 |        2 |    61700
          12 |        6 |    99560
          13 |        2 |    22220
          14 |        1 |     5720
          15 |        2 |    41300
          16 |        2 |   (null)
          17 |        8 |   174340
(17 rows)
```

- 集計の単位や条件が違う 2 つの集計を、別々の CTE で求めてから結合しています。1 回の結合で両方を集計すると、明細の数だけ注文回数が膨らみます（3-1 の Q3-1-21）。
- 顧客 16（キャンセルのみ）は購入金額がないので、LEFT JOIN で NULL になっています。

## Q7-1-09 ★★

```sql
WITH customer_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT customer_id, 購入金額
FROM customer_totals
WHERE 購入金額 > (SELECT avg(購入金額) FROM customer_totals)
ORDER BY 購入金額 DESC;
```

実行結果:

```
 customer_id | 購入金額 
-------------+----------
          17 |   174340
           1 |   102040
          12 |    99560
           6 |    83440
          11 |    61700
           2 |    61540
(6 rows)
```

- 3-4 の Q3-4-18 と同じ結果です。サブクエリを 2 回書く必要がなくなり、集計の条件を変えるときも 1 か所を直せば済みます。

## Q7-1-10 ★★

```sql
WITH product_sales AS (
    SELECT p.category_id, p.name, sum(oi.quantity) AS 販売数量
    FROM order_items AS oi
    JOIN products AS p ON p.id = oi.product_id
    GROUP BY p.id
),
category_max AS (
    SELECT category_id, max(販売数量) AS 最大
    FROM product_sales
    GROUP BY category_id
)
SELECT c.name AS カテゴリ名, s.name AS 商品名, s.販売数量
FROM product_sales AS s
JOIN category_max AS m ON m.category_id = s.category_id AND m.最大 = s.販売数量
JOIN categories AS c ON c.id = s.category_id
ORDER BY c.id;
```

実行結果:

```
 カテゴリ名 |          商品名           | 販売数量 
------------+---------------------------+----------
 PC周辺機器 | ドッキングステーション    |       10
 キーボード | テンキーレスキーボード T3 |        9
 マウス     | ワイヤレスマウス M1       |       12
 ケーブル   | USB-C ケーブル 2m         |       11
 技術書     | Java 設計パターン         |        8
 飲料       | 緑茶 500ml                |       31
(6 rows)
```

- 3-4 の Q3-4-22 と同じ結果です。相関サブクエリの中に FROM 句のサブクエリを入れる必要がなくなり、「商品ごとの販売数量 → カテゴリごとの最大 → 最大と等しい商品」の順に読めます。
- `GROUP BY p.id` でも、p.category_id と p.name は主キーに関数従属するので SELECT に書けます（2-2）。

## Q7-1-11 ★★

```sql
WITH line_amounts AS (
    SELECT oi.order_id, oi.quantity * oi.unit_price AS 金額
    FROM order_items AS oi
),
order_totals AS (
    SELECT o.customer_id, o.id, sum(l.金額) AS 合計金額
    FROM orders AS o
    JOIN line_amounts AS l ON l.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.id
),
customer_avg AS (
    SELECT customer_id, avg(合計金額) AS 平均金額
    FROM order_totals
    GROUP BY customer_id
)
SELECT c.name, round(a.平均金額) AS 平均金額
FROM customer_avg AS a
JOIN customers AS c ON c.id = a.customer_id
ORDER BY a.平均金額 DESC
LIMIT 5;
```

実行結果:

```
    name     | 平均金額 
-------------+----------
 小林 大輔   |    44180
 吉田 拓海   |    30850
 林 結衣     |    24906
 伊藤 さくら |    20860
 佐藤 健     |    20650
(5 rows)
```

- 1 段目の line_amounts は、明細 1 行ずつの金額です。段階を細かく分けると、それぞれの CTE を単独で実行して、途中の結果を確かめられます。
- 並べ替えは、四捨五入する前の平均金額で行っています。

## Q7-1-12 ★★

```sql
WITH monthly AS (
    SELECT m.month, count(o.id) AS 件数
    FROM months AS m
    LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
    GROUP BY m.month
)
SELECT cur.month, cur.件数, prev.件数 AS 前月の件数
FROM monthly AS cur
LEFT JOIN monthly AS prev ON prev.month = (cur.month - interval '1 month')::date
ORDER BY cur.month;
```

実行結果:

```
   month    | 件数 | 前月の件数 
------------+------+------------
 2025-01-01 |    3 |     (null)
 2025-02-01 |    3 |          3
 2025-03-01 |    3 |          3
 2025-04-01 |    3 |          3
 2025-05-01 |    3 |          3
 2025-06-01 |    3 |          3
 2025-07-01 |    3 |          3
 2025-08-01 |    0 |          3
 2025-09-01 |    3 |          0
 2025-10-01 |    4 |          3
 2025-11-01 |    3 |          4
 2025-12-01 |    4 |          3
 2026-01-01 |    3 |          4
 2026-02-01 |    4 |          3
 2026-03-01 |    3 |          4
 2026-04-01 |    4 |          3
 2026-05-01 |    5 |          4
 2026-06-01 |    6 |          5
(18 rows)
```

- monthly を、今月（cur）と前月（prev）の 2 つの別名で参照し、自己結合（3-3）しています。
- 最初の月（2025-01）は前月の行がないので、LEFT JOIN で NULL になります。
- `cur.month - interval '1 month'` は timestamp になるので、`::date` で date にしてから比べています。
- 前後の行の値を並べる処理は、7-3 のウィンドウ関数（lag）で、自己結合なしに書けます。

## Q7-1-13 ★★

```sql
WITH monthly AS (
    SELECT m.month, count(o.id) AS 件数
    FROM months AS m
    LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
    GROUP BY m.month
)
SELECT round(avg(件数), 2) AS 平均
FROM monthly;
```

実行結果:

```
 平均 
------
 3.33
(1 row)
```

- 3-4 の Q3-4-21 の 2 と同じ結果です。

## Q7-1-14 ★★

```sql
WITH store_category AS (
    SELECT store, category, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY store, category
)
SELECT sc.store, sc.category, sc.売上金額
FROM store_category AS sc
WHERE sc.売上金額 = (SELECT max(sc2.売上金額)
                     FROM store_category AS sc2
                     WHERE sc2.store = sc.store)
ORDER BY sc.store;
```

実行結果:

```
   store    | category | 売上金額 
------------+----------+----------
 オンライン | 書籍     |    16350
 博多店     | 雑貨     |     8920
 梅田店     | 書籍     |    20230
 渋谷店     | 雑貨     |    15120
(4 rows)
```

- 相関サブクエリ（3-4）の中でも、CTE を参照できます。CTE に別の別名（sc2）を付けて、外側の行（sc）と区別しています。

## Q7-1-15 ★★

```sql
WITH orders AS (
    SELECT * FROM public.orders WHERE status = 'cancelled'
)
SELECT count(*) FROM orders;
```

実行結果:

```
 count 
-------
     7
(1 row)
```

- 7 件（キャンセルの注文の件数）です。外側の `FROM orders` は、テーブルではなく、CTE の orders を指しています。CTE は、同じ名前の実際のテーブルを隠します（公式ドキュメント「SELECT」の WITH Clause）。
- 実際のテーブルを参照するには、スキーマ名を付けて `public.orders` と書きます（同上）。CTE の中でも `public.orders` と書いているのは、そのためです。

```sql
WITH orders AS (
    SELECT * FROM public.orders WHERE status = 'cancelled'
)
SELECT (SELECT count(*) FROM orders) AS cteの件数,
       (SELECT count(*) FROM public.orders) AS テーブルの件数;
```

実行結果:

```
 cteの件数 | テーブルの件数 
-----------+----------------
         7 |             60
(1 row)
```

- テーブルと同じ名前の CTE は、読む人を混乱させます。CTE には、cancelled_orders のような、テーブルと重ならない名前を付けます。

## Q7-1-16 ★★

```sql
WITH first_orders AS (
    SELECT customer_id, date_trunc('month', min(ordered_at))::date AS 初回の月
    FROM orders
    GROUP BY customer_id
)
SELECT 初回の月, count(*) AS 人数
FROM first_orders
GROUP BY 初回の月
ORDER BY 初回の月;
```

実行結果:

```
  初回の月  | 人数 
------------+------
 2025-01-01 |    3
 2025-02-01 |    3
 2025-03-01 |    1
 2025-04-01 |    2
 2025-05-01 |    2
 2025-07-01 |    2
 2025-11-01 |    1
 2026-01-01 |    2
 2026-04-01 |    1
(9 rows)
```

- 顧客を「初めて注文した月」でまとめる集計は、コホート分析とも呼ばれます。
- `min(ordered_at)` で最初の注文日時を求めてから、月に切り詰めています。

## Q7-1-17 ★★★

```sql
BEGIN;
CREATE TABLE work_deleted_items (
    order_id   bigint,
    line_no    integer,
    product_id bigint,
    quantity   integer,
    unit_price integer
);
WITH deleted AS (
    DELETE FROM order_items
    WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled')
    RETURNING order_id, line_no, product_id, quantity, unit_price
)
INSERT INTO work_deleted_items
SELECT * FROM deleted;
SELECT (SELECT count(*) FROM work_deleted_items) AS 移した件数,
       (SELECT count(*) FROM order_items) AS 残った明細;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 17
 移した件数 | 残った明細 
------------+------------
         17 |        129
(1 row)

ROLLBACK
```

- DELETE の RETURNING が返した行を、外側の INSERT ... SELECT で work_deleted_items に入れています（公式ドキュメント「WITH Queries」の Data-Modifying Statements in WITH）。
- `INSERT 0 17` と表示されているのは、外側の INSERT の件数です。削除した 17 行が移っています（4-4 の Q4-4-07 と同じ件数）。
- 1 つの SQL なので、削除と退避の片方だけが成功することはありません。

## Q7-1-18 ★★★

```sql
BEGIN;
WITH changed AS (
    UPDATE products SET price = round(price * 1.1)
    WHERE category_id = 9
    RETURNING old.price AS 改定前, new.price AS 改定後
)
SELECT count(*) AS 商品数, sum(改定前) AS 改定前の合計, sum(改定後) AS 改定後の合計
FROM changed;
ROLLBACK;
```

実行結果:

```
BEGIN
 商品数 | 改定前の合計 | 改定後の合計 
--------+--------------+--------------
      6 |         4990 |         5489
(1 row)

ROLLBACK
```

- RETURNING に WHERE や集計は書けませんが（4-5 の Q4-5-11）、WITH に入れれば、外側で自由に集計できます。
- 4-5 の Q4-5-06 の 6 商品の価格を足した値と一致します。

## Q7-1-19 ★★★

```sql
BEGIN;
WITH t AS (
    UPDATE products SET price = price + 100 WHERE id = 1 RETURNING *
)
SELECT id, price FROM products WHERE id = 1;
ROLLBACK;
```

実行結果:

```
BEGIN
 id | price 
----+-------
  1 | 24800
(1 row)

ROLLBACK
```

```sql
BEGIN;
WITH t AS (
    UPDATE products SET price = price + 100 WHERE id = 1 RETURNING *
)
SELECT id, price FROM t;
ROLLBACK;
```

実行結果:

```
BEGIN
 id | price 
----+-------
  1 | 24900
(1 row)

ROLLBACK
```

- 1 つ目は更新前の 24800、2 つ目は更新後の 24900 です。
- WITH の中の文と外側の問い合わせは、同じスナップショットで実行されるので、外側から products を読んでも、WITH の中の UPDATE の結果は見えません。変更の結果を外側に渡せるのは、RETURNING の結果（t）だけです（公式ドキュメント「WITH Queries」）。
- 公式ドキュメントにも、この 2 つとほぼ同じ例で説明があります。

## Q7-1-20 ★★★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
WITH incoming (seq, product_id, stock) AS (
    VALUES (1, 2, 25), (2, 2, 40), (3, 3, 30)
),
latest AS (
    SELECT DISTINCT ON (product_id) product_id, stock
    FROM incoming
    ORDER BY product_id, seq DESC
)
INSERT INTO work_stock (product_id, stock)
SELECT product_id, stock FROM latest
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
INSERT 0 2
 product_id | stock 
------------+-------
          1 |    10
          2 |    40
          3 |    30
(3 rows)

ROLLBACK
```

- 取り込みデータ（incoming）→ 重複を除いたデータ（latest）→ UPSERT、と段階に分けています。4-6 の Q4-6-12 の解答より、何をしているかが読み取りやすくなります。
- 商品 2 は seq が大きい 40 が採用されています。
