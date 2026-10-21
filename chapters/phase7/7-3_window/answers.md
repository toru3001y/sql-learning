# 7-3 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q7-3-01 ★

```sql
SELECT name, price,
       row_number() OVER (ORDER BY price DESC) AS 番号
FROM products
ORDER BY 番号;
```

実行結果:

```
              name              | price | 番号 
--------------------------------+-------+------
 メカニカルキーボード K1        | 24800 |    1
 モニターアーム                 | 19800 |    2
 ドッキングステーション         | 15800 |    3
 テンキーレスキーボード T3      | 12800 |    4
 ゲーミングマウス G5            |  9800 |    5
 静音キーボード S2              |  9800 |    6
 トラックボール TB              |  7980 |    7
 薄型キーボード L4              |  5000 |    8
 Web カメラ HD                  |  4980 |    9
 PostgreSQL 徹底解説            |  4800 |   10
 ワイヤレスマウス M1            |  3980 |   11
 Java 設計パターン              |  3800 |   12
 Web API 設計                   |  3500 |   13
 SQL 実践入門                   |  3200 |   14
 アルゴリズム図鑑               |  2980 |   15
 snake_case で書く Python       |  2800 |   16
 Docker 入門 旧版               |  2600 |   17
 USB ハブ 4ポート               |  2480 |   18
 炭酸水 500ml 24本              |  2380 |   19
 キーボード用パームレスト       |  1980 |   20
 Lightning - usb-c 変換ケーブル |  1980 |   21
 USB-C ケーブル 2m              |  1580 |   22
 HDMI ケーブル 2m               |  1480 |   23
 USB-C ケーブル 1m              |  1280 |   24
 ミネラルウォーター 2L 6本      |  1080 |   25
 有線マウス W0                  |  1000 |   26
 ドリップコーヒー 10袋          |   980 |   27
 エナジードリンク 250ml         |   220 |   28
 果汁100%オレンジジュース       |   180 |   29
 緑茶 500ml                     |   150 |   30
(30 rows)
```

- 9,800 円と 1,980 円の商品は 2 つずつあり、row_number では別の番号になります。同じ価格の 2 商品のどちらが先の番号になるかは決まりません（公式ドキュメント「Window Functions」のチュートリアル）。決めたいなら、`ORDER BY price DESC, id` のように並べ替えのキーを加えます。

## Q7-3-02 ★

```sql
SELECT name, price,
       round(avg(price) OVER ()) AS 全体の平均
FROM products
ORDER BY price DESC
LIMIT 5;
```

実行結果:

```
           name            | price | 全体の平均 
---------------------------+-------+------------
 メカニカルキーボード K1   | 24800 |       5173
 モニターアーム            | 19800 |       5173
 ドッキングステーション    | 15800 |       5173
 テンキーレスキーボード T3 | 12800 |       5173
 静音キーボード S2         |  9800 |       5173
(5 rows)
```

- 30 行出ます。上の結果は、先頭の 5 行だけを表示しています。
- `OVER ()` は、すべての行を 1 つのパーティションとして計算します。2-1 の `SELECT avg(price) FROM products` と違い、行が 1 行にまとまりません。

## Q7-3-03 ★

```sql
SELECT category_id, name, price,
       round(avg(price) OVER (PARTITION BY category_id)) AS カテゴリの平均
FROM products
ORDER BY category_id, price;
```

実行結果:

```
 category_id |              name              | price | カテゴリの平均 
-------------+--------------------------------+-------+----------------
           2 | USB ハブ 4ポート               |  2480 |          10765
           2 | Web カメラ HD                  |  4980 |          10765
           2 | ドッキングステーション         | 15800 |          10765
           2 | モニターアーム                 | 19800 |          10765
           3 | キーボード用パームレスト       |  1980 |          10876
           3 | 薄型キーボード L4              |  5000 |          10876
           3 | 静音キーボード S2              |  9800 |          10876
           3 | テンキーレスキーボード T3      | 12800 |          10876
           3 | メカニカルキーボード K1        | 24800 |          10876
           4 | 有線マウス W0                  |  1000 |           5690
           4 | ワイヤレスマウス M1            |  3980 |           5690
           4 | トラックボール TB              |  7980 |           5690
           4 | ゲーミングマウス G5            |  9800 |           5690
           5 | USB-C ケーブル 1m              |  1280 |           1580
           5 | HDMI ケーブル 2m               |  1480 |           1580
           5 | USB-C ケーブル 2m              |  1580 |           1580
           5 | Lightning - usb-c 変換ケーブル |  1980 |           1580
           7 | Docker 入門 旧版               |  2600 |           3383
           7 | snake_case で書く Python       |  2800 |           3383
           7 | アルゴリズム図鑑               |  2980 |           3383
           7 | SQL 実践入門                   |  3200 |           3383
           7 | Web API 設計                   |  3500 |           3383
           7 | Java 設計パターン              |  3800 |           3383
           7 | PostgreSQL 徹底解説            |  4800 |           3383
           9 | 緑茶 500ml                     |   150 |            832
           9 | 果汁100%オレンジジュース       |   180 |            832
           9 | エナジードリンク 250ml         |   220 |            832
           9 | ドリップコーヒー 10袋          |   980 |            832
           9 | ミネラルウォーター 2L 6本      |  1080 |            832
           9 | 炭酸水 500ml 24本              |  2380 |            832
(30 rows)
```

## Q7-3-04 ★

```sql
SELECT store, id,
       row_number() OVER (PARTITION BY store ORDER BY id) AS 店舗内の番号
FROM sales
WHERE id <= 20
ORDER BY store, id;
```

実行結果:

```
   store    | id | 店舗内の番号 
------------+----+--------------
 オンライン |  5 |            1
 オンライン | 11 |            2
 オンライン | 12 |            3
 オンライン | 16 |            4
 オンライン | 19 |            5
 博多店     |  7 |            1
 博多店     | 14 |            2
 博多店     | 17 |            3
 博多店     | 20 |            4
 梅田店     |  3 |            1
 梅田店     |  4 |            2
 梅田店     |  9 |            3
 梅田店     | 15 |            4
 渋谷店     |  1 |            1
 渋谷店     |  2 |            2
 渋谷店     |  6 |            3
 渋谷店     |  8 |            4
 渋谷店     | 10 |            5
 渋谷店     | 13 |            6
 渋谷店     | 18 |            7
(20 rows)
```

- PARTITION BY store で、店舗ごとに 1 から数え直しています。
- WHERE で id が 20 以下の行に絞った後で番号を振るので、店舗内の番号は、その 20 行の中での番号です。

## Q7-3-05 ★

```sql
SELECT category_id, name, price,
       max(price) OVER (PARTITION BY category_id) AS カテゴリの最高価格
FROM products
ORDER BY category_id, price DESC;
```

実行結果:

```
 category_id |              name              | price | カテゴリの最高価格 
-------------+--------------------------------+-------+--------------------
           2 | モニターアーム                 | 19800 |              19800
           2 | ドッキングステーション         | 15800 |              19800
           2 | Web カメラ HD                  |  4980 |              19800
           2 | USB ハブ 4ポート               |  2480 |              19800
           3 | メカニカルキーボード K1        | 24800 |              24800
           3 | テンキーレスキーボード T3      | 12800 |              24800
           3 | 静音キーボード S2              |  9800 |              24800
           3 | 薄型キーボード L4              |  5000 |              24800
           3 | キーボード用パームレスト       |  1980 |              24800
           4 | ゲーミングマウス G5            |  9800 |               9800
           4 | トラックボール TB              |  7980 |               9800
           4 | ワイヤレスマウス M1            |  3980 |               9800
           4 | 有線マウス W0                  |  1000 |               9800
           5 | Lightning - usb-c 変換ケーブル |  1980 |               1980
           5 | USB-C ケーブル 2m              |  1580 |               1980
           5 | HDMI ケーブル 2m               |  1480 |               1980
           5 | USB-C ケーブル 1m              |  1280 |               1980
           7 | PostgreSQL 徹底解説            |  4800 |               4800
           7 | Java 設計パターン              |  3800 |               4800
           7 | Web API 設計                   |  3500 |               4800
           7 | SQL 実践入門                   |  3200 |               4800
           7 | アルゴリズム図鑑               |  2980 |               4800
           7 | snake_case で書く Python       |  2800 |               4800
           7 | Docker 入門 旧版               |  2600 |               4800
           9 | 炭酸水 500ml 24本              |  2380 |               2380
           9 | ミネラルウォーター 2L 6本      |  1080 |               2380
           9 | ドリップコーヒー 10袋          |   980 |               2380
           9 | エナジードリンク 250ml         |   220 |               2380
           9 | 果汁100%オレンジジュース       |   180 |               2380
           9 | 緑茶 500ml                     |   150 |               2380
(30 rows)
```

## Q7-3-06 ★

```sql
SELECT id, ordered_at,
       lag(ordered_at) OVER (ORDER BY ordered_at) AS 前回の注文日時
FROM orders
WHERE customer_id = 17
ORDER BY ordered_at;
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

- 3-4 の Q3-4-25 と同じ結果です。相関サブクエリより短く書けます。
- 最初の注文には前の行がないので、NULL です（公式ドキュメント「Window Functions」の lag）。

## Q7-3-07 ★

```sql
SELECT id, ordered_at,
       lead(ordered_at) OVER (ORDER BY ordered_at) AS 次の注文日時
FROM orders
WHERE customer_id = 17
ORDER BY ordered_at;
```

実行結果:

```
 id |       ordered_at       |      次の注文日時      
----+------------------------+------------------------
  3 | 2025-01-27 21:05:00+09 | 2025-03-29 16:40:00+09
  9 | 2025-03-29 16:40:00+09 | 2025-06-17 12:00:00+09
 17 | 2025-06-17 12:00:00+09 | 2025-09-27 20:45:00+09
 24 | 2025-09-27 20:45:00+09 | 2025-12-20 10:30:00+09
 34 | 2025-12-20 10:30:00+09 | 2026-03-01 08:40:00+09
 43 | 2026-03-01 08:40:00+09 | 2026-05-09 19:45:00+09
 51 | 2026-05-09 19:45:00+09 | 2026-06-29 10:15:00+09
 60 | 2026-06-29 10:15:00+09 | (null)
(8 rows)
```

## Q7-3-08 ★

```sql
SELECT id, name, count(*) OVER () AS 全体の人数
FROM customers
ORDER BY id
LIMIT 5;
```

実行結果:

```
 id |   name    | 全体の人数 
----+-----------+------------
  1 | 山田 太郎 |         20
  2 | 鈴木 花子 |         20
  3 | 佐藤 健   |         20
  4 | 高橋 美咲 |         20
  5 | 田中 一郎 |         20
(5 rows)
```

- 20 行出ます。上の結果は、先頭の 5 行だけを表示しています。
- アプリの一覧画面で、「1 ページ分の行」と「全体の件数」を 1 回の問い合わせで取得するときにも使われる書き方です。

## Q7-3-09 ★

```sql
SELECT name, price,
       rank() OVER (ORDER BY price DESC) AS 順位
FROM products
ORDER BY 順位, name
LIMIT 8;
```

実行結果:

```
           name            | price | 順位 
---------------------------+-------+------
 メカニカルキーボード K1   | 24800 |    1
 モニターアーム            | 19800 |    2
 ドッキングステーション    | 15800 |    3
 テンキーレスキーボード T3 | 12800 |    4
 ゲーミングマウス G5       |  9800 |    5
 静音キーボード S2         |  9800 |    5
 トラックボール TB         |  7980 |    7
 薄型キーボード L4         |  5000 |    8
(8 rows)
```

- 9,800 円の 2 商品が同じ 5 位で、次は 7 位になっています。

## Q7-3-10 ★

```sql
WITH counted AS (
    SELECT id, store, count(*) OVER (PARTITION BY store) AS 店舗の件数
    FROM sales
)
SELECT id, store, 店舗の件数
FROM counted
WHERE id <= 10
ORDER BY id;
```

実行結果:

```
 id |   store    | 店舗の件数 
----+------------+------------
  1 | 渋谷店     |         35
  2 | 渋谷店     |         35
  3 | 梅田店     |         31
  4 | 梅田店     |         31
  5 | オンライン |         38
  6 | 渋谷店     |         35
  7 | 博多店     |         16
  8 | 渋谷店     |         35
  9 | 梅田店     |         31
 10 | 渋谷店     |         35
(10 rows)
```

- 「sales 全体での件数」を出すので、ウィンドウ関数は WHERE で絞る**前**の行で計算する必要があります。CTE の中で件数を求め、外側で id を絞っています。
- 典型的な誤答: `SELECT id, store, count(*) OVER (PARTITION BY store) FROM sales WHERE id <= 10`。ウィンドウ関数は WHERE を通った後の行で計算されるので、「id が 10 以下の行の中での件数」になってしまいます（公式ドキュメント「Window Functions」のチュートリアル）。

```sql
SELECT id, store, count(*) OVER (PARTITION BY store) AS 店舗の件数
FROM sales
WHERE id <= 10
ORDER BY id;
```

実行結果:

```
 id |   store    | 店舗の件数 
----+------------+------------
  1 | 渋谷店     |          5
  2 | 渋谷店     |          5
  3 | 梅田店     |          3
  4 | 梅田店     |          3
  5 | オンライン |          1
  6 | 渋谷店     |          5
  7 | 博多店     |          1
  8 | 渋谷店     |          5
  9 | 梅田店     |          3
 10 | 渋谷店     |          5
(10 rows)
```

## Q7-3-11 ★★

```sql
SELECT name, price,
       row_number() OVER (ORDER BY price DESC) AS row_number,
       rank()       OVER (ORDER BY price DESC) AS rank,
       dense_rank() OVER (ORDER BY price DESC) AS dense_rank
FROM products
WHERE price BETWEEN 1000 AND 3000
ORDER BY price DESC, name;
```

実行結果:

```
              name              | price | row_number | rank | dense_rank 
--------------------------------+-------+------------+------+------------
 アルゴリズム図鑑               |  2980 |          1 |    1 |          1
 snake_case で書く Python       |  2800 |          2 |    2 |          2
 Docker 入門 旧版               |  2600 |          3 |    3 |          3
 USB ハブ 4ポート               |  2480 |          4 |    4 |          4
 炭酸水 500ml 24本              |  2380 |          5 |    5 |          5
 Lightning - usb-c 変換ケーブル |  1980 |          7 |    6 |          6
 キーボード用パームレスト       |  1980 |          6 |    6 |          6
 USB-C ケーブル 2m              |  1580 |          8 |    8 |          7
 HDMI ケーブル 2m               |  1480 |          9 |    9 |          8
 USB-C ケーブル 1m              |  1280 |         10 |   10 |          9
 ミネラルウォーター 2L 6本      |  1080 |         11 |   11 |         10
 有線マウス W0                  |  1000 |         12 |   12 |         11
(12 rows)
```

- 1,980 円の 2 商品は、rank と dense_rank では同じ順位です。row_number では別の番号になります。
- 1,980 円の 2 商品は rank も dense_rank も 6 位です。次の商品（1,580 円）は、rank では 7 を飛ばして 8 位、dense_rank では飛ばさずに 7 位です。
- 「上位 3 件」のように件数で区切るとき、rank は同順位をすべて含めるので 3 件より多くなることがあり、row_number は必ず 3 件ですが、同順位のどれが入るかが決まりません。

## Q7-3-12 ★★

```sql
WITH product_sales AS (
    SELECT p.category_id, p.name, sum(oi.quantity) AS 販売数量
    FROM order_items AS oi
    JOIN products AS p ON p.id = oi.product_id
    GROUP BY p.id
),
ranked AS (
    SELECT category_id, name, 販売数量,
           rank() OVER (PARTITION BY category_id ORDER BY 販売数量 DESC) AS 順位
    FROM product_sales
)
SELECT category_id, name, 販売数量
FROM ranked
WHERE 順位 = 1
ORDER BY category_id;
```

実行結果:

```
 category_id |           name            | 販売数量 
-------------+---------------------------+----------
           2 | ドッキングステーション    |       10
           3 | テンキーレスキーボード T3 |        9
           4 | ワイヤレスマウス M1       |       12
           5 | USB-C ケーブル 2m         |       11
           7 | Java 設計パターン         |        8
           9 | 緑茶 500ml                |       31
(6 rows)
```

- rank で、同じ数量の商品が同じ 1 位になるので、すべて表示されます。
- 2-3 の DISTINCT ON は、同じ数量でも 1 行だけを残しました。3-4 の Q3-4-22（相関サブクエリ）は、この解答と同じく、同じ数量の商品をすべて残します。
- ウィンドウ関数の中（`ORDER BY 販売数量 DESC`）でも、集約の結果（CTE の列）を使えます。

## Q7-3-13 ★★

```sql
SELECT name, price, rank() OVER (ORDER BY price DESC) AS 順位
FROM products
WHERE 順位 <= 5;
```

実行結果:

```
ERROR:  column "順位" does not exist
LINE 3: WHERE 順位 <= 5;
              ^
HINT:  Perhaps you meant to reference the column "products.id".
```

- WHERE は SELECT より前に処理されるので、SELECT の別名（順位）は使えません（2-4）。
- 別名ではなく `rank() OVER (...)` を WHERE に書いても、ウィンドウ関数は WHERE に書けないのでエラーになります（README の 4 節）。
- 直し方: CTE で順位を求めてから、外側で絞ります。

```sql
WITH ranked AS (
    SELECT name, price, rank() OVER (ORDER BY price DESC) AS 順位
    FROM products
)
SELECT name, price, 順位
FROM ranked
WHERE 順位 <= 5
ORDER BY 順位, name;
```

実行結果:

```
           name            | price | 順位 
---------------------------+-------+------
 メカニカルキーボード K1   | 24800 |    1
 モニターアーム            | 19800 |    2
 ドッキングステーション    | 15800 |    3
 テンキーレスキーボード T3 | 12800 |    4
 ゲーミングマウス G5       |  9800 |    5
 静音キーボード S2         |  9800 |    5
(6 rows)
```

- 9,800 円の 2 商品が同じ 5 位なので、6 行になります。

## Q7-3-14 ★★

```sql
WITH daily AS (
    SELECT sold_on, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY sold_on
)
SELECT sold_on, 売上金額,
       sum(売上金額) OVER (ORDER BY sold_on) AS 累計
FROM daily
ORDER BY sold_on
LIMIT 10;
```

実行結果:

```
  sold_on   | 売上金額 | 累計  
------------+----------+-------
 2026-04-01 |      440 |   440
 2026-04-02 |     2040 |  2480
 2026-04-03 |      780 |  3260
 2026-04-04 |     1450 |  4710
 2026-04-05 |      260 |  4970
 2026-04-06 |      440 |  5410
 2026-04-07 |      560 |  5970
 2026-04-08 |      320 |  6290
 2026-04-12 |     2340 |  8630
 2026-04-13 |     5160 | 13790
(10 rows)
```

- 先に CTE で日ごとに 1 行にしているので、sold_on が同じ行はありません。そのため、既定のフレームでも 1 日ずつ積み上がります（Q7-3-21 と比べてください）。

## Q7-3-15 ★★

```sql
WITH daily AS (
    SELECT sold_on, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY sold_on
)
SELECT sold_on, 売上金額,
       round(avg(売上金額) OVER (ORDER BY sold_on ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)) AS 移動平均
FROM daily
ORDER BY sold_on
LIMIT 10;
```

実行結果:

```
  sold_on   | 売上金額 | 移動平均 
------------+----------+----------
 2026-04-01 |      440 |      440
 2026-04-02 |     2040 |     1240
 2026-04-03 |      780 |     1087
 2026-04-04 |     1450 |     1423
 2026-04-05 |      260 |      830
 2026-04-06 |      440 |      717
 2026-04-07 |      560 |      420
 2026-04-08 |      320 |      440
 2026-04-12 |     2340 |     1073
 2026-04-13 |     5160 |     2607
(10 rows)
```

- `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` で、「2 行前から現在の行まで」の 3 行を平均しています（公式ドキュメント「Value Expressions」の Window Function Calls）。

## Q7-3-16 ★★

```sql
SELECT customer_id, id, ordered_at::date AS 注文日,
       ordered_at::date - lag(ordered_at::date) OVER (PARTITION BY customer_id ORDER BY ordered_at) AS 前回からの日数
FROM orders
WHERE status <> 'cancelled'
  AND customer_id IN (1, 2)
ORDER BY customer_id, ordered_at;
```

実行結果:

```
 customer_id | id |   注文日   | 前回からの日数 
-------------+----+------------+----------------
           1 |  1 | 2025-01-08 |         (null)
           1 |  8 | 2025-03-18 |             69
           1 | 28 | 2025-10-30 |            226
           1 | 37 | 2026-01-19 |             81
           1 | 50 | 2026-05-02 |            103
           2 |  4 | 2025-02-03 |         (null)
           2 | 16 | 2025-06-09 |            126
           2 | 30 | 2025-11-16 |            160
           2 | 44 | 2026-03-12 |            116
           2 | 55 | 2026-06-01 |             81
(10 rows)
```

- `PARTITION BY customer_id` で、顧客ごとに前の注文をたどっています。顧客が変わると、最初の注文の前回からの日数は NULL です。
- `date - date` は日数です（3-3 の Q3-3-18）。

## Q7-3-17 ★★

```sql
WITH monthly AS (
    SELECT m.month, count(o.id) AS 件数
    FROM months AS m
    LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
    GROUP BY m.month
)
SELECT month, 件数,
       lag(件数) OVER (ORDER BY month) AS 前月,
       件数 - lag(件数) OVER (ORDER BY month) AS 増減
FROM monthly
ORDER BY month;
```

実行結果:

```
   month    | 件数 |  前月  |  増減  
------------+------+--------+--------
 2025-01-01 |    3 | (null) | (null)
 2025-02-01 |    3 |      3 |      0
 2025-03-01 |    3 |      3 |      0
 2025-04-01 |    3 |      3 |      0
 2025-05-01 |    3 |      3 |      0
 2025-06-01 |    3 |      3 |      0
 2025-07-01 |    3 |      3 |      0
 2025-08-01 |    0 |      3 |     -3
 2025-09-01 |    3 |      0 |      3
 2025-10-01 |    4 |      3 |      1
 2025-11-01 |    3 |      4 |     -1
 2025-12-01 |    4 |      3 |      1
 2026-01-01 |    3 |      4 |     -1
 2026-02-01 |    4 |      3 |      1
 2026-03-01 |    3 |      4 |     -1
 2026-04-01 |    4 |      3 |      1
 2026-05-01 |    5 |      4 |      1
 2026-06-01 |    6 |      5 |      1
(18 rows)
```

- 7-1 の Q7-1-12 の自己結合と同じ結果を、lag で書いています。
- lag は「1 行前」なので、月の一覧に抜けがないことが前提です。months を左にして 0 件の月も行にしているので、1 行前が必ず前月になります。

## Q7-3-18 ★★

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額,
       round(sum(quantity * unit_price) * 100.0 / sum(sum(quantity * unit_price)) OVER (), 1) AS 割合
FROM sales
GROUP BY store
ORDER BY 売上金額 DESC;
```

実行結果:

```
   store    | 売上金額 | 割合 
------------+----------+------
 オンライン |    43374 | 32.8
 梅田店     |    37394 | 28.2
 渋谷店     |    36678 | 27.7
 博多店     |    14950 | 11.3
(4 rows)
```

- `sum(sum(...)) OVER ()` は、GROUP BY で求めた店舗ごとの合計（内側の sum）を、ウィンドウ関数で全体に足し合わせています。ウィンドウ関数は集約関数の後に計算されるので、ウィンドウ関数の引数に集約関数を書けます（公式ドキュメント「Window Functions」のチュートリアル）。
- 3-4 の Q3-4-20 はスカラーサブクエリで全体の合計を求めました。

## Q7-3-19 ★★

```sql
WITH customer_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT customer_id, 購入金額,
       ntile(4) OVER (ORDER BY 購入金額 DESC) AS グループ
FROM customer_totals
ORDER BY 購入金額 DESC;
```

実行結果:

```
 customer_id | 購入金額 | グループ 
-------------+----------+----------
          17 |   174340 |        1
           1 |   102040 |        1
          12 |    99560 |        1
           6 |    83440 |        1
          11 |    61700 |        2
           2 |    61540 |        2
           3 |    54800 |        2
           9 |    44180 |        2
           4 |    42920 |        3
          15 |    41300 |        3
           8 |    34420 |        3
          10 |    31040 |        3
           7 |    27660 |        4
          13 |    22220 |        4
           5 |    10600 |        4
          14 |     5720 |        4
(16 rows)
```

- 16 人を 4 つのグループに分けるので、1 グループ 4 人です。ntile は、行をできるだけ均等に分けます（公式ドキュメント「Window Functions」）。

## Q7-3-20 ★★

```sql
SELECT category_id, name, price,
       rank() OVER w AS 順位,
       max(price) OVER w - price AS 最高価格との差
FROM products
WINDOW w AS (PARTITION BY category_id ORDER BY price DESC)
ORDER BY category_id, 順位;
```

実行結果:

```
 category_id |              name              | price | 順位 | 最高価格との差 
-------------+--------------------------------+-------+------+----------------
           2 | モニターアーム                 | 19800 |    1 |              0
           2 | ドッキングステーション         | 15800 |    2 |           4000
           2 | Web カメラ HD                  |  4980 |    3 |          14820
           2 | USB ハブ 4ポート               |  2480 |    4 |          17320
           3 | メカニカルキーボード K1        | 24800 |    1 |              0
           3 | テンキーレスキーボード T3      | 12800 |    2 |          12000
           3 | 静音キーボード S2              |  9800 |    3 |          15000
           3 | 薄型キーボード L4              |  5000 |    4 |          19800
           3 | キーボード用パームレスト       |  1980 |    5 |          22820
           4 | ゲーミングマウス G5            |  9800 |    1 |              0
           4 | トラックボール TB              |  7980 |    2 |           1820
           4 | ワイヤレスマウス M1            |  3980 |    3 |           5820
           4 | 有線マウス W0                  |  1000 |    4 |           8800
           5 | Lightning - usb-c 変換ケーブル |  1980 |    1 |              0
           5 | USB-C ケーブル 2m              |  1580 |    2 |            400
           5 | HDMI ケーブル 2m               |  1480 |    3 |            500
           5 | USB-C ケーブル 1m              |  1280 |    4 |            700
           7 | PostgreSQL 徹底解説            |  4800 |    1 |              0
           7 | Java 設計パターン              |  3800 |    2 |           1000
           7 | Web API 設計                   |  3500 |    3 |           1300
           7 | SQL 実践入門                   |  3200 |    4 |           1600
           7 | アルゴリズム図鑑               |  2980 |    5 |           1820
           7 | snake_case で書く Python       |  2800 |    6 |           2000
           7 | Docker 入門 旧版               |  2600 |    7 |           2200
           9 | 炭酸水 500ml 24本              |  2380 |    1 |              0
           9 | ミネラルウォーター 2L 6本      |  1080 |    2 |           1300
           9 | ドリップコーヒー 10袋          |   980 |    3 |           1400
           9 | エナジードリンク 250ml         |   220 |    4 |           2160
           9 | 果汁100%オレンジジュース       |   180 |    5 |           2200
           9 | 緑茶 500ml                     |   150 |    6 |           2230
(30 rows)
```

- `max(price) OVER w` は、既定のフレーム（先頭から現在の行のピアまで）で計算されます。価格の高い順に並べているので、先頭の行が最高価格で、フレームに必ず含まれます。そのため、カテゴリの最高価格と同じ値になります。
- 並べ替えの向きが逆（安い順）だと、max は「その行までの最大」になり、カテゴリの最高価格にはなりません。フレームの影響を受けたくないときは、ORDER BY のない OVER（`PARTITION BY category_id` だけ）を別に使います。

## Q7-3-21 ★★★

```sql
SELECT sold_on, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER (ORDER BY sold_on) AS 累計
FROM sales
WHERE sold_on <= '2026-04-03'
ORDER BY sold_on, id;
```

実行結果:

```
  sold_on   | id | 金額 | 累計 
------------+----+------+------
 2026-04-01 |  1 |  320 |  440
 2026-04-01 |  2 |  120 |  440
 2026-04-02 |  3 | 2040 | 2480
 2026-04-03 |  4 |  780 | 3260
(4 rows)
```

- ORDER BY を書いたときの既定のフレームは、「先頭から、現在の行と ORDER BY の値が同じ行（ピア）の最後まで」です（公式ドキュメント「Window Functions」のチュートリアル）。
- 2026-04-01 の 2 行は、sold_on が同じなのでピアです。どちらの行でも、フレームに 2 行とも含まれるので、累計が同じになります。

直し方 1: 並べ替えのキーを加えて、ピアをなくす

```sql
SELECT sold_on, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER (ORDER BY sold_on, id) AS 累計
FROM sales
WHERE sold_on <= '2026-04-03'
ORDER BY sold_on, id;
```

実行結果:

```
  sold_on   | id | 金額 | 累計 
------------+----+------+------
 2026-04-01 |  1 |  320 |  320
 2026-04-01 |  2 |  120 |  440
 2026-04-02 |  3 | 2040 | 2480
 2026-04-03 |  4 |  780 | 3260
(4 rows)
```

直し方 2: フレームを ROWS で指定する

```sql
SELECT sold_on, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER (ORDER BY sold_on, id
                                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS 累計
FROM sales
WHERE sold_on <= '2026-04-03'
ORDER BY sold_on, id;
```

実行結果:

```
  sold_on   | id | 金額 | 累計 
------------+----+------+------
 2026-04-01 |  1 |  320 |  320
 2026-04-01 |  2 |  120 |  440
 2026-04-02 |  3 | 2040 | 2480
 2026-04-03 |  4 |  780 | 3260
(4 rows)
```

- ROWS の CURRENT ROW は、ピアではなく現在の行そのものです（公式ドキュメント「Value Expressions」の Window Function Calls）。
- 2 でも ORDER BY に id を加えています。ORDER BY が sold_on だけだと、同じ日の行のどちらが先に足されるかが決まらず、途中の累計の値が決まりません。

## Q7-3-22 ★★★

```sql
SELECT name, price,
       first_value(name) OVER (ORDER BY price) AS 最安,
       last_value(name) OVER (ORDER BY price) AS 最高
FROM products
WHERE category_id = 9
ORDER BY price;
```

実行結果:

```
           name            | price |    最安    |           最高            
---------------------------+-------+------------+---------------------------
 緑茶 500ml                |   150 | 緑茶 500ml | 緑茶 500ml
 果汁100%オレンジジュース  |   180 | 緑茶 500ml | 果汁100%オレンジジュース
 エナジードリンク 250ml    |   220 | 緑茶 500ml | エナジードリンク 250ml
 ドリップコーヒー 10袋     |   980 | 緑茶 500ml | ドリップコーヒー 10袋
 ミネラルウォーター 2L 6本 |  1080 | 緑茶 500ml | ミネラルウォーター 2L 6本
 炭酸水 500ml 24本         |  2380 | 緑茶 500ml | 炭酸水 500ml 24本
(6 rows)
```

- last_value が、その行自身の商品名になっています。
- last_value は、フレームの最後の行の値を返します。既定のフレームは「先頭から現在の行（とそのピア）まで」なので、フレームの最後は現在の行です（公式ドキュメント「Window Functions」）。
- first_value は、フレームの先頭（パーティションの先頭）なので、期待どおり最安の商品になります。

```sql
SELECT name, price,
       first_value(name) OVER w AS 最安,
       last_value(name) OVER w AS 最高
FROM products
WHERE category_id = 9
WINDOW w AS (ORDER BY price ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
ORDER BY price;
```

実行結果:

```
           name            | price |    最安    |       最高        
---------------------------+-------+------------+-------------------
 緑茶 500ml                |   150 | 緑茶 500ml | 炭酸水 500ml 24本
 果汁100%オレンジジュース  |   180 | 緑茶 500ml | 炭酸水 500ml 24本
 エナジードリンク 250ml    |   220 | 緑茶 500ml | 炭酸水 500ml 24本
 ドリップコーヒー 10袋     |   980 | 緑茶 500ml | 炭酸水 500ml 24本
 ミネラルウォーター 2L 6本 |  1080 | 緑茶 500ml | 炭酸水 500ml 24本
 炭酸水 500ml 24本         |  2380 | 緑茶 500ml | 炭酸水 500ml 24本
(6 rows)
```

- フレームを「先頭から最後まで」（`UNBOUNDED FOLLOWING`）に広げると、last_value がパーティションの最後の行になります。
- 別解: `first_value(name) OVER (ORDER BY price DESC)` で、降順の先頭を取っても最高価格の商品になります。

## Q7-3-23 ★★★

```sql
WITH item_sales AS (
    SELECT store, item, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY store, item
),
ranked AS (
    SELECT store, item, 売上金額,
           rank() OVER (PARTITION BY store ORDER BY 売上金額 DESC) AS 順位
    FROM item_sales
)
SELECT store, 順位, item, 売上金額
FROM ranked
WHERE 順位 <= 3
ORDER BY store, 順位, item;
```

実行結果:

```
   store    | 順位 |        item        | 売上金額 
------------+------+--------------------+----------
 オンライン |    1 | 技術書             |    11400
 オンライン |    2 | モバイルバッテリー |     8940
 オンライン |    3 | イヤホン           |     5940
 博多店     |    1 | イヤホン           |     5940
 博多店     |    2 | モバイルバッテリー |     2980
 博多店     |    3 | 弁当 幕の内        |     2720
 梅田店     |    1 | 技術書             |    19000
 梅田店     |    2 | 弁当 幕の内        |     5440
 梅田店     |    3 | サンドイッチ       |     3040
 渋谷店     |    1 | モバイルバッテリー |     8940
 渋谷店     |    2 | 弁当 幕の内        |     8160
 渋谷店     |    3 | イヤホン           |     5940
(12 rows)
```

- 集計（CTE 1）→ 店舗ごとの順位（CTE 2）→ 絞り込み（外側）の 3 段です。
- rank なので、3 位に同じ金額の品名が 2 つあれば、4 行になります。

## Q7-3-24 ★★★

```sql
WITH days AS (
    SELECT DISTINCT sold_on
    FROM sales
    WHERE store = '渋谷店'
),
gaps AS (
    SELECT lag(sold_on) OVER (ORDER BY sold_on) AS 前の売上日,
           sold_on AS 売上日,
           sold_on - lag(sold_on) OVER (ORDER BY sold_on) AS 間隔
    FROM days
)
SELECT 前の売上日, 売上日, 間隔
FROM gaps
WHERE 間隔 = (SELECT max(間隔) FROM gaps);
```

実行結果:

```
 前の売上日 |   売上日   | 間隔 
------------+------------+------
 2026-06-08 | 2026-06-14 |    6
(1 row)
```

- 同じ日に複数の売上があるので、先に DISTINCT で売上日を 1 行ずつにしています。そうしないと、同じ日どうしの間隔（0 日）が混ざります。
- 最初の売上日は前の売上日がないので、間隔が NULL です。max は NULL を無視します（2-1）。

## Q7-3-25 ★★★

```sql
WITH numbered AS (
    SELECT customer_id, id, ordered_at,
           row_number() OVER (PARTITION BY customer_id ORDER BY ordered_at, id) AS 回
    FROM orders
),
first_two AS (
    SELECT customer_id,
           max(ordered_at) FILTER (WHERE 回 = 1) AS 初回,
           max(ordered_at) FILTER (WHERE 回 = 2) AS 二回目
    FROM numbered
    WHERE 回 <= 2
    GROUP BY customer_id
)
SELECT customer_id, 初回, 二回目, 二回目::date - 初回::date AS 日数
FROM first_two
WHERE 二回目 IS NOT NULL
ORDER BY customer_id;
```

実行結果:

```
 customer_id |          初回          |         二回目         | 日数 
-------------+------------------------+------------------------+------
           1 | 2025-01-08 19:42:00+09 | 2025-03-18 20:00:00+09 |   69
           2 | 2025-02-03 08:20:00+09 | 2025-06-09 18:15:00+09 |  126
           3 | 2025-04-02 09:05:00+09 | 2025-10-10 13:40:00+09 |  191
           4 | 2025-01-15 12:10:00+09 | 2025-06-28 21:35:00+09 |  164
           5 | 2025-05-30 07:45:00+09 | 2026-04-18 21:10:00+09 |  323
           6 | 2025-03-05 10:15:00+09 | 2025-09-02 19:00:00+09 |  181
           7 | 2025-07-04 10:50:00+09 | 2025-12-28 16:05:00+09 |  177
           8 | 2025-02-24 13:30:00+09 | 2025-04-26 11:55:00+09 |   61
          10 | 2025-04-14 23:10:00+09 | 2025-10-21 21:25:00+09 |  190
          11 | 2025-11-05 17:35:00+09 | 2026-05-23 22:15:00+09 |  199
          12 | 2025-02-11 22:47:00+09 | 2025-05-06 14:25:00+09 |   84
          13 | 2025-07-26 15:20:00+09 | 2026-04-11 20:35:00+09 |  259
          15 | 2026-01-30 08:30:00+09 | 2026-06-18 18:30:00+09 |  139
          16 | 2025-05-19 20:30:00+09 | 2025-11-28 23:40:00+09 |  193
          17 | 2025-01-27 21:05:00+09 | 2025-03-29 16:40:00+09 |   61
(15 rows)
```

- row_number で顧客ごとの注文に 1, 2, 3, … と番号を付け、1 回目と 2 回目の行を FILTER（2-1）で横に並べています。
- `ORDER BY ordered_at, id` で、注文日時が同じ注文（顧客 12 の 39 と 40）も、id の小さい方を先にしています。
- 注文が 1 回だけの顧客（9 と 14）は、二回目が NULL なので WHERE で除いています。
- 別解: `lead(ordered_at) OVER (PARTITION BY customer_id ORDER BY ordered_at, id)` を CTE で求め、row_number が 1 の行だけを残すと、初回の行に 2 回目の日時が並びます。
