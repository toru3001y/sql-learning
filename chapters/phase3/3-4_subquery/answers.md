# 3-4 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q3-4-01 ★

```sql
SELECT name, price
FROM products
WHERE price > (SELECT avg(price) FROM products);
```

実行結果:

```
           name            | price 
---------------------------+-------
 メカニカルキーボード K1   | 24800
 静音キーボード S2         |  9800
 テンキーレスキーボード T3 | 12800
 ゲーミングマウス G5       |  9800
 トラックボール TB         |  7980
 モニターアーム            | 19800
 ドッキングステーション    | 15800
(7 rows)
```

- 典型的な誤答: `WHERE price > avg(price)`。WHERE には集約関数を書けません（2-2）。サブクエリにすれば、平均価格を先に 1 つの値として求めてから比べられます。

```sql
SELECT name, price
FROM products
WHERE price > avg(price);
```

実行結果:

```
ERROR:  aggregate functions are not allowed in WHERE
LINE 3: WHERE price > avg(price);
                      ^
```

## Q3-4-02 ★

```sql
SELECT name, price
FROM products
WHERE price = (SELECT max(price) FROM products);
```

実行結果:

```
          name           | price 
-------------------------+-------
 メカニカルキーボード K1 | 24800
(1 row)
```

- 2-1 の Q2-1-25 の `ORDER BY price DESC LIMIT 1` は、同じ価格の商品が 2 つあっても 1 つしか出ません。この書き方なら、最高価格と等しい商品がすべて出ます。

## Q3-4-03 ★

```sql
SELECT name, price
FROM products
WHERE price = (SELECT min(price) FROM products);
```

実行結果:

```
    name    | price 
------------+-------
 緑茶 500ml |   150
(1 row)
```

## Q3-4-04 ★

```sql
SELECT id, name
FROM customers
WHERE id IN (SELECT customer_id FROM orders)
ORDER BY id;
```

実行結果:

```
 id |    name     
----+-------------
  1 | 山田 太郎
  2 | 鈴木 花子
  3 | 佐藤 健
  4 | 高橋 美咲
  5 | 田中 一郎
  6 | 伊藤 さくら
  7 | 渡辺 翔
  8 | 中村 由美
  9 | 小林 大輔
 10 | 加藤 愛
 11 | 吉田 拓海
 12 | 山本 真理
 13 | 松本 蓮
 14 | 井上 陽菜
 15 | 佐藤 健
 16 | 木村 修
 17 | 林 結衣
(17 rows)
```

- サブクエリは customer_id の 60 行（重複あり）を返しますが、IN は「含まれるかどうか」だけを見るので、結果の顧客は重複しません。

## Q3-4-05 ★

```sql
SELECT name, price
FROM products
WHERE category_id IN (SELECT id FROM categories WHERE name = '技術書');
```

実行結果:

```
           name           | price 
--------------------------+-------
 SQL 実践入門             |  3200
 PostgreSQL 徹底解説      |  4800
 Java 設計パターン        |  3800
 snake_case で書く Python |  2800
 Docker 入門 旧版         |  2600
 Web API 設計             |  3500
 アルゴリズム図鑑         |  2980
(7 rows)
```

- サブクエリの結果が 1 行だけなので、`=` で書いても動きます。ただし、同じ名前のカテゴリが 2 つあるとサブクエリが 2 行を返し、`=` ではエラーになります（Q3-4-15）。IN なら、何行でも動きます。

## Q3-4-06 ★

```sql
SELECT name, price,
       round(price - (SELECT avg(price) FROM products)) AS 平均との差
FROM products
WHERE category_id = 9;
```

実行結果:

```
           name            | price | 平均との差 
---------------------------+-------+------------
 果汁100%オレンジジュース  |   180 |      -4993
 緑茶 500ml                |   150 |      -5023
 ドリップコーヒー 10袋     |   980 |      -4193
 ミネラルウォーター 2L 6本 |  1080 |      -4093
 エナジードリンク 250ml    |   220 |      -4953
 炭酸水 500ml 24本         |  2380 |      -2793
(6 rows)
```

- サブクエリの中には WHERE がないので、全商品の平均です。外側の WHERE（飲料だけ）は、サブクエリには影響しません。

## Q3-4-07 ★

```sql
SELECT count(*) AS 件数
FROM sales
WHERE store = '渋谷店'
  AND unit_price > (SELECT avg(unit_price) FROM sales WHERE store = '渋谷店');
```

実行結果:

```
 件数 
------
    7
(1 row)
```

## Q3-4-08 ★

```sql
SELECT max(t.合計金額) AS 最大, min(t.合計金額) AS 最小, round(avg(t.合計金額)) AS 平均
FROM (SELECT order_id, sum(quantity * unit_price) AS 合計金額
      FROM order_items
      GROUP BY order_id) AS t;
```

実行結果:

```
 最大  | 最小 | 平均  
-------+------+-------
 61440 |  440 | 17087
(1 row)
```

- サブクエリの中で付けた別名（合計金額）は、外側では `t.合計金額` のように列名として使えます。

## Q3-4-09 ★

```sql
SELECT id, customer_id, ordered_at
FROM orders
WHERE ordered_at = (SELECT max(ordered_at) FROM orders);
```

実行結果:

```
 id | customer_id |       ordered_at       
----+-------------+------------------------
 60 |          17 | 2026-06-29 10:15:00+09
(1 row)
```

## Q3-4-10 ★

```sql
SELECT max(t.注文件数) AS 最大の件数
FROM (SELECT customer_id, count(*) AS 注文件数
      FROM orders
      GROUP BY customer_id) AS t;
```

実行結果:

```
 最大の件数 
------------
          8
(1 row)
```

- `max(count(*))` のように集約関数を入れ子にするとエラーになる（README の 4 節）ので、サブクエリで 2 段階に分けています。

## Q3-4-11 ★★

```sql
SELECT p.category_id, p.name, p.price
FROM products AS p
WHERE p.price = (SELECT min(p2.price)
                 FROM products AS p2
                 WHERE p2.category_id = p.category_id)
ORDER BY p.category_id;
```

実行結果:

```
 category_id |           name           | price 
-------------+--------------------------+-------
           2 | USB ハブ 4ポート         |  2480
           3 | キーボード用パームレスト |  1980
           4 | 有線マウス W0            |  1000
           5 | USB-C ケーブル 1m        |  1280
           7 | Docker 入門 旧版         |  2600
           9 | 緑茶 500ml               |   150
(6 rows)
```

- 外側の商品 p ごとに、同じカテゴリの最安値をサブクエリで求めています（README の 5 節）。
- 別解: カテゴリごとの最安値を FROM 句のサブクエリで求めて結合する

```sql
SELECT p.category_id, p.name, p.price
FROM products AS p
JOIN (SELECT category_id, min(price) AS 最安値
      FROM products
      GROUP BY category_id) AS m
  ON m.category_id = p.category_id AND m.最安値 = p.price
ORDER BY p.category_id;
```

実行結果:

```
 category_id |           name           | price 
-------------+--------------------------+-------
           2 | USB ハブ 4ポート         |  2480
           3 | キーボード用パームレスト |  1980
           4 | 有線マウス W0            |  1000
           5 | USB-C ケーブル 1m        |  1280
           7 | Docker 入門 旧版         |  2600
           9 | 緑茶 500ml               |   150
(6 rows)
```

## Q3-4-12 ★★

```sql
SELECT customer_id, id, ordered_at
FROM orders
WHERE (customer_id, ordered_at) IN (SELECT customer_id, max(ordered_at)
                                    FROM orders
                                    GROUP BY customer_id)
ORDER BY customer_id, id;
```

実行結果:

```
 customer_id | id |       ordered_at       
-------------+----+------------------------
           1 | 50 | 2026-05-02 11:20:00+09
           2 | 55 | 2026-06-01 12:05:00+09
           3 | 46 | 2026-04-03 10:25:00+09
           4 | 54 | 2026-05-30 15:00:00+09
           5 | 48 | 2026-04-18 21:10:00+09
           6 | 52 | 2026-05-16 07:55:00+09
           7 | 57 | 2026-06-12 09:40:00+09
           8 | 56 | 2026-06-07 20:10:00+09
           9 | 36 | 2026-01-07 14:45:00+09
          10 | 59 | 2026-06-23 21:50:00+09
          11 | 53 | 2026-05-23 22:15:00+09
          12 | 39 | 2026-02-14 20:00:00+09
          12 | 40 | 2026-02-14 20:00:00+09
          13 | 47 | 2026-04-11 20:35:00+09
          14 | 49 | 2026-04-27 13:50:00+09
          15 | 58 | 2026-06-18 18:30:00+09
          16 | 31 | 2025-11-28 23:40:00+09
          17 | 60 | 2026-06-29 10:15:00+09
(18 rows)
```

- 18 行です。注文した顧客は 17 人ですが、顧客 12 の最新の注文日時の注文が 2 件（39 と 40）あるので、1 行多くなります。
- 2-3 の Q2-3-09（DISTINCT ON）は、顧客ごとに必ず 1 行だけを残すので 17 行でした。
- 「同じ日時の注文もすべてほしい」ならこの書き方、「必ず 1 行にしたい」なら DISTINCT ON と並べ替えのキーの追加（Q2-3-14）を使います。

## Q3-4-13 ★★

```sql
SELECT p.category_id, p.name, p.price
FROM products AS p
WHERE p.price > (SELECT avg(p2.price)
                 FROM products AS p2
                 WHERE p2.category_id = p.category_id)
ORDER BY p.category_id, p.price;
```

実行結果:

```
 category_id |              name              | price 
-------------+--------------------------------+-------
           2 | ドッキングステーション         | 15800
           2 | モニターアーム                 | 19800
           3 | テンキーレスキーボード T3      | 12800
           3 | メカニカルキーボード K1        | 24800
           4 | トラックボール TB              |  7980
           4 | ゲーミングマウス G5            |  9800
           5 | Lightning - usb-c 変換ケーブル |  1980
           7 | Web API 設計                   |  3500
           7 | Java 設計パターン              |  3800
           7 | PostgreSQL 徹底解説            |  4800
           9 | ドリップコーヒー 10袋          |   980
           9 | ミネラルウォーター 2L 6本      |  1080
           9 | 炭酸水 500ml 24本              |  2380
(13 rows)
```

## Q3-4-14 ★★

```sql
SELECT c.id, c.name,
       (SELECT count(*)
        FROM orders AS o
        WHERE o.customer_id = c.id AND o.status <> 'cancelled') AS 注文件数
FROM customers AS c
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 注文件数 
----+-------------+----------
  1 | 山田 太郎   |        5
  2 | 鈴木 花子   |        5
  3 | 佐藤 健     |        3
  4 | 高橋 美咲   |        4
  5 | 田中 一郎   |        2
  6 | 伊藤 さくら |        4
  7 | 渡辺 翔     |        3
  8 | 中村 由美   |        4
  9 | 小林 大輔   |        1
 10 | 加藤 愛     |        3
 11 | 吉田 拓海   |        2
 12 | 山本 真理   |        5
 13 | 松本 蓮     |        2
 14 | 井上 陽菜   |        1
 15 | 佐藤 健     |        2
 16 | 木村 修     |        0
 17 | 林 結衣     |        7
 18 | 清水 悠斗   |        0
 19 | 森 美月     |        0
 20 | 池田 誠     |        0
(20 rows)
```

- 3-2 の Q3-2-13 の LEFT JOIN（条件を ON に書く）と同じ結果です。相関サブクエリなら、ON と WHERE の違いを気にせずに、条件をサブクエリの WHERE に書けます。

## Q3-4-15 ★★

```sql
SELECT name,
       (SELECT ordered_at FROM orders WHERE customer_id = 1) AS 注文日時
FROM customers
WHERE id = 1;
```

実行結果:

```
ERROR:  more than one row returned by a subquery used as an expression
```

- 顧客 1 の注文は 6 件あるので、サブクエリが 6 行を返します。スカラーサブクエリは 1 行 1 列でなければならないので、エラーになります（公式ドキュメント「Value Expressions」の Scalar Subqueries）。
- 直し方: 集約関数で 1 行にします。

```sql
SELECT name,
       (SELECT max(ordered_at) FROM orders WHERE customer_id = 1) AS 注文日時
FROM customers
WHERE id = 1;
```

実行結果:

```
   name    |        注文日時        
-----------+------------------------
 山田 太郎 | 2026-05-02 11:20:00+09
(1 row)
```

## Q3-4-16 ★★

```sql
SELECT id, name
FROM customers
WHERE id IN (SELECT customer_id, status FROM orders WHERE status = 'cancelled');
```

実行結果:

```
ERROR:  subquery has too many columns
LINE 3: WHERE id IN (SELECT customer_id, status FROM orders WHERE st...
                 ^
```

- `式 IN (サブクエリ)` のサブクエリは、1 列だけを返す必要があります（公式ドキュメント「Subquery Expressions」の IN）。2 列を返しているのでエラーになります。
- 直し方: サブクエリの SELECT を customer_id だけにします（README の 2 節）。

## Q3-4-17 ★★

```sql
SELECT p.category_id,
       sum(p.stock) AS 在庫数,
       COALESCE(sum(t.販売数量), 0) AS 販売数量
FROM products AS p
LEFT JOIN (SELECT product_id, sum(quantity) AS 販売数量
           FROM order_items
           GROUP BY product_id) AS t ON t.product_id = p.id
GROUP BY p.category_id
ORDER BY p.category_id;
```

実行結果:

```
 category_id | 在庫数 | 販売数量 
-------------+--------+----------
           2 |     70 |       24
           3 |    102 |       28
           4 |    163 |       26
           5 |    390 |       34
           7 |     76 |       24
           9 |   1075 |       98
(6 rows)
```

- 在庫数は、3-1 の Q3-1-22 の「商品だけで在庫数を合計する」の結果と一致します。
- 販売数量は、明細を先に商品ごとに集計してから結合しているので、商品 1 つにつき 1 行のまま結合されます（README の 6 節）。

## Q3-4-18 ★★

```sql
SELECT t.customer_id, t.購入金額
FROM (SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
      FROM orders AS o
      JOIN order_items AS oi ON oi.order_id = o.id
      WHERE o.status <> 'cancelled'
      GROUP BY o.customer_id) AS t
WHERE t.購入金額 > (SELECT avg(t2.購入金額)
                    FROM (SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
                          FROM orders AS o
                          JOIN order_items AS oi ON oi.order_id = o.id
                          WHERE o.status <> 'cancelled'
                          GROUP BY o.customer_id) AS t2)
ORDER BY t.購入金額 DESC;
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

- 同じサブクエリを 2 回書いています。長くなるので、Phase 7 の CTE（WITH 句）を使うと、1 回だけ書いて使い回せます。
- 平均は「購入した顧客（キャンセル以外の注文がある顧客）」の平均です。購入のない顧客を 0 円として含めると、平均が下がります。

## Q3-4-19 ★★

```sql
SELECT id, name
FROM customers
WHERE id IN (SELECT o.customer_id
             FROM orders AS o
             JOIN order_items AS oi ON oi.order_id = o.id
             GROUP BY o.id
             HAVING sum(oi.quantity * oi.unit_price) >= 30000)
ORDER BY id;
```

実行結果:

```
 id |    name     
----+-------------
  1 | 山田 太郎
  2 | 鈴木 花子
  3 | 佐藤 健
  6 | 伊藤 さくら
  9 | 小林 大輔
 11 | 吉田 拓海
 12 | 山本 真理
 17 | 林 結衣
(8 rows)
```

- サブクエリで、合計金額が 30,000 円以上の注文の顧客 id を求めています。`GROUP BY o.id` でも、o.customer_id は orders の主キー（o.id）に関数従属するので、SELECT に書けます（2-2）。
- 同じ顧客が該当の注文を 2 件持っていても、IN なので顧客は 1 行です。

## Q3-4-20 ★★

```sql
SELECT st.name,
       sum(s.quantity * s.unit_price) AS 売上金額,
       round(sum(s.quantity * s.unit_price) * 100.0
             / (SELECT sum(quantity * unit_price) FROM sales), 1) AS 割合
FROM stores AS st
JOIN sales AS s ON s.store = st.name
GROUP BY st.name
ORDER BY st.name;
```

実行結果:

```
  name  | 売上金額 | 割合 
--------+----------+------
 博多店 |    14950 | 11.3
 梅田店 |    37394 | 28.2
 渋谷店 |    36678 | 27.7
(3 rows)
```

- 分母のスカラーサブクエリは、stores と結合していないので、オンラインを含む sales 全体の合計（132,396 円）です。
- `* 100.0` で numeric にしてから割っています。`* 100` だと bigint どうしの割り算になり、小数点以下が切り捨てられます（1-5、2-1 の Q2-1-23）。
- 3 店舗の割合を足しても 100% になりません。残りはオンラインの分です。

## Q3-4-21 ★★★

```sql
SELECT round(avg(t.件数), 2) AS 平均
FROM (SELECT date_trunc('month', ordered_at) AS 月, count(*) AS 件数
      FROM orders
      GROUP BY date_trunc('month', ordered_at)) AS t;
```

実行結果:

```
 平均 
------
 3.53
(1 row)
```

```sql
SELECT round(avg(t.件数), 2) AS 平均
FROM (SELECT m.month, count(o.id) AS 件数
      FROM months AS m
      LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
      GROUP BY m.month) AS t;
```

実行結果:

```
 平均 
------
 3.33
(1 row)
```

- 1 は、注文のある 17 か月で割っています（60 ÷ 17）。
- 2 は、months の 18 か月で割っています（60 ÷ 18）。2025-08 の 0 件の行があるので、分母が 1 つ増えます。
- 「データのない期間を 0 として扱うか」で平均が変わります。月の一覧（マスタ）がないと、1 の値しか出せません。

## Q3-4-22 ★★★

```sql
SELECT c.name AS カテゴリ名, p.name AS 商品名, t.販売数量
FROM (SELECT product_id, sum(quantity) AS 販売数量
      FROM order_items
      GROUP BY product_id) AS t
JOIN products AS p ON p.id = t.product_id
JOIN categories AS c ON c.id = p.category_id
WHERE t.販売数量 = (SELECT max(t2.販売数量)
                    FROM (SELECT oi.product_id, sum(oi.quantity) AS 販売数量
                          FROM order_items AS oi
                          GROUP BY oi.product_id) AS t2
                    JOIN products AS p2 ON p2.id = t2.product_id
                    WHERE p2.category_id = p.category_id)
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

- 外側で商品ごとの販売数量を求め、相関サブクエリで「同じカテゴリの商品の販売数量の最大値」を求めて比べています。
- 相関サブクエリの中の FROM 句にも、サブクエリを書けます。外側の `p.category_id` を、サブクエリの WHERE で参照しています。
- この形も、Phase 7 の CTE やウィンドウ関数を使うと、ずっと短く書けます。

## Q3-4-23 ★★★

```sql
SELECT c.id, c.name,
       (SELECT o.id
        FROM orders AS o
        WHERE o.customer_id = c.id
        ORDER BY o.ordered_at DESC, o.id DESC
        LIMIT 1) AS 最新の注文id
FROM customers AS c
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 最新の注文id 
----+-------------+--------------
  1 | 山田 太郎   |           50
  2 | 鈴木 花子   |           55
  3 | 佐藤 健     |           46
  4 | 高橋 美咲   |           54
  5 | 田中 一郎   |           48
  6 | 伊藤 さくら |           52
  7 | 渡辺 翔     |           57
  8 | 中村 由美   |           56
  9 | 小林 大輔   |           36
 10 | 加藤 愛     |           59
 11 | 吉田 拓海   |           53
 12 | 山本 真理   |           40
 13 | 松本 蓮     |           47
 14 | 井上 陽菜   |           49
 15 | 佐藤 健     |           58
 16 | 木村 修     |           31
 17 | 林 結衣     |           60
 18 | 清水 悠斗   |       (null)
 19 | 森 美月     |       (null)
 20 | 池田 誠     |       (null)
(20 rows)
```

- 集約関数を使わないスカラーサブクエリは、対象が 0 行のとき 0 行を返します。スカラーサブクエリが 0 行を返すと、結果は NULL になります（公式ドキュメント「Value Expressions」の Scalar Subqueries）。そのため、注文のない顧客 18〜20 は NULL です。
- `LIMIT 1` で 1 行にしているので、エラーになりません。`o.id DESC` で、同じ日時の注文（顧客 12 の 39 と 40）のうち、id の大きい 40 が選ばれるように決めています（2-3 の Q2-3-14）。

## Q3-4-24 ★★★

```sql
SELECT s.store, count(*) AS 件数
FROM sales AS s
WHERE s.quantity * s.unit_price > (SELECT avg(s2.quantity * s2.unit_price)
                                   FROM sales AS s2
                                   WHERE s2.store = s.store)
GROUP BY s.store
ORDER BY s.store;
```

実行結果:

```
   store    | 件数 
------------+------
 オンライン |   12
 博多店     |    4
 梅田店     |    9
 渋谷店     |   10
(4 rows)
```

- 相関サブクエリは WHERE で評価され、残った行が GROUP BY で店舗ごとに数えられます（2-4 の処理の順序）。
- 平均は店舗ごとに違うので、同じ金額の売上でも、店舗によって「平均を超える」かどうかが変わります。

## Q3-4-25 ★★★

```sql
SELECT o.id, o.ordered_at,
       (SELECT max(o2.ordered_at)
        FROM orders AS o2
        WHERE o2.customer_id = o.customer_id
          AND o2.ordered_at < o.ordered_at) AS 前回の注文日時
FROM orders AS o
WHERE o.customer_id = 17
ORDER BY o.ordered_at;
```

実行結果:

```
 id |       ordered_at       |     前回の注文日時     
----+------------------------+------------------------
  3 | 2025-01-27 21:05:00+09 | (null)
  9 | 2025-03-29 16:40:00+09 | 2025-01-27 21:05:00+09
 17 | 2025-06-17 12:00:00+09 | 2025-03-29 16:40:00+09
 24 | 2025-09-27 20:45:00+09 | 2025-06-17 12:00:00+09
 34 | 2025-12-20 10:30:00+09 | 2025-09-27 20:45:00+09
 43 | 2026-03-01 08:40:00+09 | 2025-12-20 10:30:00+09
 51 | 2026-05-09 19:45:00+09 | 2026-03-01 08:40:00+09
 60 | 2026-06-29 10:15:00+09 | 2026-05-09 19:45:00+09
(8 rows)
```

- 「同じ顧客の、この注文より前の注文」の最も新しい日時が、1 つ前の注文日時です。
- 最初の注文には、それより前の注文がないので、max の入力が 0 行になり NULL です（2-1）。
- 前後の行を参照する処理は、Phase 7 のウィンドウ関数（lag）で、より簡単に書けます。
