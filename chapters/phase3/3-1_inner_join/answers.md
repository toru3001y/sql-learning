# 3-1 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q3-1-01 ★

```sql
SELECT oi.line_no, p.name, oi.quantity
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 3
ORDER BY oi.line_no;
```

実行結果:

```
 line_no |          name           | quantity 
---------+-------------------------+----------
       1 | メカニカルキーボード K1 |        1
(1 row)
```

- order_items の product_id と、products の id が等しい行どうしを組み合わせています。

## Q3-1-02 ★

```sql
SELECT o.id, o.ordered_at, c.name
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE o.id BETWEEN 1 AND 10
ORDER BY o.id;
```

実行結果:

```
 id |       ordered_at       |    name     
----+------------------------+-------------
  1 | 2025-01-08 19:42:00+09 | 山田 太郎
  2 | 2025-01-15 12:10:00+09 | 高橋 美咲
  3 | 2025-01-27 21:05:00+09 | 林 結衣
  4 | 2025-02-03 08:20:00+09 | 鈴木 花子
  5 | 2025-02-11 22:47:00+09 | 山本 真理
  6 | 2025-02-24 13:30:00+09 | 中村 由美
  7 | 2025-03-05 10:15:00+09 | 伊藤 さくら
  8 | 2025-03-18 20:00:00+09 | 山田 太郎
  9 | 2025-03-29 16:40:00+09 | 林 結衣
 10 | 2025-04-02 09:05:00+09 | 佐藤 健
(10 rows)
```

## Q3-1-03 ★

```sql
SELECT p.name, p.price, c.name AS カテゴリ名
FROM products AS p
JOIN categories AS c ON c.id = p.category_id
ORDER BY p.id;
```

実行結果:

```
              name              | price | カテゴリ名 
--------------------------------+-------+------------
 メカニカルキーボード K1        | 24800 | キーボード
 静音キーボード S2              |  9800 | キーボード
 テンキーレスキーボード T3      | 12800 | キーボード
 薄型キーボード L4              |  5000 | キーボード
 ワイヤレスマウス M1            |  3980 | マウス
 ゲーミングマウス G5            |  9800 | マウス
 トラックボール TB              |  7980 | マウス
 有線マウス W0                  |  1000 | マウス
 USB-C ケーブル 1m              |  1280 | ケーブル
 USB-C ケーブル 2m              |  1580 | ケーブル
 HDMI ケーブル 2m               |  1480 | ケーブル
 Lightning - usb-c 変換ケーブル |  1980 | ケーブル
 USB ハブ 4ポート               |  2480 | PC周辺機器
 モニターアーム                 | 19800 | PC周辺機器
 Web カメラ HD                  |  4980 | PC周辺機器
 ドッキングステーション         | 15800 | PC周辺機器
 SQL 実践入門                   |  3200 | 技術書
 PostgreSQL 徹底解説            |  4800 | 技術書
 Java 設計パターン              |  3800 | 技術書
 snake_case で書く Python       |  2800 | 技術書
 Docker 入門 旧版               |  2600 | 技術書
 Web API 設計                   |  3500 | 技術書
 果汁100%オレンジジュース       |   180 | 飲料
 緑茶 500ml                     |   150 | 飲料
 ドリップコーヒー 10袋          |   980 | 飲料
 ミネラルウォーター 2L 6本      |  1080 | 飲料
 エナジードリンク 250ml         |   220 | 飲料
 炭酸水 500ml 24本              |  2380 | 飲料
 アルゴリズム図鑑               |  2980 | 技術書
 キーボード用パームレスト       |  1980 | キーボード
(30 rows)
```

- products と categories の両方に name の列があります。カテゴリの name に別名 `カテゴリ名` を付けないと、結果の列名が 2 つとも name になって区別しにくくなります。

## Q3-1-04 ★

```sql
SELECT s.id, s.store, s.item, st.prefecture
FROM sales AS s
JOIN stores AS st ON st.name = s.store
WHERE s.id BETWEEN 1 AND 10;
```

実行結果:

```
 id | store  |     item     | prefecture 
----+--------+--------------+------------
  1 | 渋谷店 | おにぎり 鮭  | 東京都
  2 | 渋谷店 | ボールペン   | 東京都
  3 | 梅田店 | 弁当 幕の内  | 大阪府
  4 | 梅田店 | 文庫本       | 大阪府
  6 | 渋谷店 | おにぎり 鮭  | 東京都
  7 | 博多店 | コーヒー 缶  | 福岡県
  8 | 渋谷店 | カップ麺     | 東京都
  9 | 梅田店 | ノート A5    | 大阪府
 10 | 渋谷店 | サンドイッチ | 東京都
(9 rows)
```

- 9 行です。id 5 はオンラインの売上で、stores にオンラインがないので、結合の相手がなく、INNER JOIN の結果から消えます。
- 結合の条件は、主キーと外部キーでなくてもかまいません。ここでは店舗名の文字列どうしで結合しています。

## Q3-1-05 ★

```sql
SELECT order_items.line_no, products.name, order_items.quantity
FROM order_items
JOIN products ON products.id = order_items.product_id
WHERE order_items.order_id = 3
ORDER BY order_items.line_no;
```

実行結果:

```
 line_no |          name           | quantity 
---------+-------------------------+----------
       1 | メカニカルキーボード K1 |        1
(1 row)
```

- Q3-1-01 と同じ結果です。別名を使うと短く書けます。

## Q3-1-06 ★

```sql
SELECT p.name, oi.quantity, oi.unit_price, oi.quantity * oi.unit_price AS 金額
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 5
ORDER BY oi.line_no;
```

実行結果:

```
       name       | quantity | unit_price | 金額  
------------------+----------+------------+-------
 緑茶 500ml       |        6 |        140 |   840
 HDMI ケーブル 2m |        2 |       1480 |  2960
 モニターアーム   |        1 |      19800 | 19800
(3 rows)
```

- 金額は、注文時点の単価（order_items.unit_price）で計算します。商品の現在の価格（products.price）で計算すると、価格が変わった商品の金額が変わってしまいます（Q3-1-14）。

## Q3-1-07 ★

```sql
SELECT o.id, o.ordered_at, o.status, p.name, oi.quantity
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE o.customer_id = 1
ORDER BY o.id, oi.line_no;
```

実行結果:

```
 id |       ordered_at       |  status   |           name            | quantity 
----+------------------------+-----------+---------------------------+----------
  1 | 2025-01-08 19:42:00+09 | delivered | メカニカルキーボード K1   |        1
  1 | 2025-01-08 19:42:00+09 | delivered | Docker 入門 旧版          |        1
  8 | 2025-03-18 20:00:00+09 | delivered | SQL 実践入門              |        1
  8 | 2025-03-18 20:00:00+09 | delivered | モニターアーム            |        1
  8 | 2025-03-18 20:00:00+09 | delivered | Java 設計パターン         |        2
 20 | 2025-07-15 22:05:00+09 | cancelled | 薄型キーボード L4         |        1
 20 | 2025-07-15 22:05:00+09 | cancelled | モニターアーム            |        1
 20 | 2025-07-15 22:05:00+09 | cancelled | snake_case で書く Python  |        1
 28 | 2025-10-30 09:10:00+09 | delivered | 炭酸水 500ml 24本         |        2
 28 | 2025-10-30 09:10:00+09 | delivered | ミネラルウォーター 2L 6本 |        1
 28 | 2025-10-30 09:10:00+09 | delivered | snake_case で書く Python  |        1
 37 | 2026-01-19 21:15:00+09 | delivered | メカニカルキーボード K1   |        1
 50 | 2026-05-02 11:20:00+09 | shipped   | テンキーレスキーボード T3 |        1
(13 rows)
```

- 注文の情報（ordered_at、status）は、明細の数だけ繰り返されます（README の 6 節）。

## Q3-1-08 ★

```sql
SELECT p.name, p.price
FROM products AS p
JOIN categories AS c ON c.id = p.category_id
WHERE c.name = '技術書';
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

- 結合した後なら、WHERE で相手のテーブルの列（c.name）を条件にできます。

## Q3-1-09 ★

```sql
SELECT o.id, c.name, o.ordered_at
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE c.prefecture = '大阪府'
ORDER BY o.id;
```

実行結果:

```
 id |   name    |       ordered_at       
----+-----------+------------------------
  3 | 林 結衣   | 2025-01-27 21:05:00+09
  6 | 中村 由美 | 2025-02-24 13:30:00+09
  9 | 林 結衣   | 2025-03-29 16:40:00+09
 10 | 佐藤 健   | 2025-04-02 09:05:00+09
 11 | 加藤 愛   | 2025-04-14 23:10:00+09
 12 | 中村 由美 | 2025-04-26 11:55:00+09
 17 | 林 結衣   | 2025-06-17 12:00:00+09
 24 | 林 結衣   | 2025-09-27 20:45:00+09
 25 | 中村 由美 | 2025-10-01 00:15:00+09
 26 | 佐藤 健   | 2025-10-10 13:40:00+09
 27 | 加藤 愛   | 2025-10-21 21:25:00+09
 34 | 林 結衣   | 2025-12-20 10:30:00+09
 42 | 中村 由美 | 2026-02-27 22:30:00+09
 43 | 林 結衣   | 2026-03-01 08:40:00+09
 45 | 加藤 愛   | 2026-03-24 19:20:00+09
 46 | 佐藤 健   | 2026-04-03 10:25:00+09
 51 | 林 結衣   | 2026-05-09 19:45:00+09
 56 | 中村 由美 | 2026-06-07 20:10:00+09
 59 | 加藤 愛   | 2026-06-23 21:50:00+09
 60 | 林 結衣   | 2026-06-29 10:15:00+09
(20 rows)
```

## Q3-1-10 ★

```sql
SELECT st.name, count(*) AS 件数
FROM stores AS st
JOIN sales AS s ON s.store = st.name
GROUP BY st.name
ORDER BY st.name;
```

実行結果:

```
  name  | 件数 
--------+------
 博多店 |   16
 梅田店 |   31
 渋谷店 |   35
(3 rows)
```

- 新宿店は sales に行がないので、INNER JOIN の結果に残らず、件数 0 の行も出ません。0 件の店舗も出す方法は 3-2 で扱います。

## Q3-1-11 ★★

```sql
SELECT o.id, c.name, sum(oi.quantity * oi.unit_price) AS 合計金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.id, c.name
ORDER BY o.id
LIMIT 10;
```

実行結果:

```
 id |    name     | 合計金額 
----+-------------+----------
  1 | 山田 太郎   |    25400
  2 | 高橋 美咲   |     9140
  3 | 林 結衣     |    22800
  4 | 鈴木 花子   |     1760
  5 | 山本 真理   |    23600
  6 | 中村 由美   |    13060
  7 | 伊藤 さくら |     5780
  8 | 山田 太郎   |    30400
  9 | 林 結衣     |    25880
 10 | 佐藤 健     |    14440
(10 rows)
```

- SELECT に c.name を書くので、GROUP BY にも c.name を入れています。
- 別解: `GROUP BY o.id, c.id` と書くと、c.name は c.id（customers の主キー）に関数従属するので、GROUP BY に書かなくても SELECT に書けます（2-2 の 2 節）。

```sql
SELECT o.id, c.name, sum(oi.quantity * oi.unit_price) AS 合計金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.id, c.id
ORDER BY o.id
LIMIT 10;
```

実行結果:

```
 id |    name     | 合計金額 
----+-------------+----------
  1 | 山田 太郎   |    25400
  2 | 高橋 美咲   |     9140
  3 | 林 結衣     |    22800
  4 | 鈴木 花子   |     1760
  5 | 山本 真理   |    23600
  6 | 中村 由美   |    13060
  7 | 伊藤 さくら |     5780
  8 | 山田 太郎   |    30400
  9 | 林 結衣     |    25880
 10 | 佐藤 健     |    14440
(10 rows)
```

## Q3-1-12 ★★

```sql
SELECT c.id, c.name, sum(oi.quantity * oi.unit_price) AS 購入金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.id
ORDER BY 購入金額 DESC;
```

実行結果:

```
 id |    name     | 購入金額 
----+-------------+----------
 17 | 林 結衣     |   174340
  1 | 山田 太郎   |   102040
 12 | 山本 真理   |    99560
  6 | 伊藤 さくら |    83440
 11 | 吉田 拓海   |    61700
  2 | 鈴木 花子   |    61540
  3 | 佐藤 健     |    54800
  9 | 小林 大輔   |    44180
  4 | 高橋 美咲   |    42920
 15 | 佐藤 健     |    41300
  8 | 中村 由美   |    34420
 10 | 加藤 愛     |    31040
  7 | 渡辺 翔     |    27660
 13 | 松本 蓮     |    22220
  5 | 田中 一郎   |    10600
 14 | 井上 陽菜   |     5720
(16 rows)
```

- 同姓同名の顧客（佐藤 健、id 3 と 15）がいるので、名前だけでグループ化すると 2 人の金額が合算されてしまいます。主キーの c.id でグループ化しています。

## Q3-1-13 ★★

```sql
SELECT c.name AS カテゴリ名,
       sum(oi.quantity) AS 販売数量,
       sum(oi.quantity * oi.unit_price) AS 販売金額
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
JOIN categories AS c ON c.id = p.category_id
GROUP BY c.name
ORDER BY 販売金額 DESC;
```

実行結果:

```
 カテゴリ名 | 販売数量 | 販売金額 
------------+----------+----------
 キーボード |       28 |   367600
 PC周辺機器 |       24 |   313960
 マウス     |       26 |   149460
 技術書     |       24 |    84600
 飲料       |       98 |    55180
 ケーブル   |       34 |    54420
(6 rows)
```

- キャンセルの注文も含めています。キャンセルを除く場合は、orders とも結合して `WHERE o.status <> 'cancelled'` を加えます。

## Q3-1-14 ★★

```sql
SELECT oi.order_id, p.name, oi.unit_price AS 注文時の単価, p.price AS 現在の価格,
       p.price - oi.unit_price AS 差額
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.unit_price <> p.price
ORDER BY oi.order_id, oi.line_no;
```

実行結果:

```
 order_id |          name           | 注文時の単価 | 現在の価格 | 差額 
----------+-------------------------+--------------+------------+------
        1 | メカニカルキーボード K1 |        22800 |      24800 | 2000
        3 | メカニカルキーボード K1 |        22800 |      24800 | 2000
        5 | 緑茶 500ml              |          140 |        150 |   10
        6 | 緑茶 500ml              |          140 |        150 |   10
        8 | SQL 実践入門            |         3000 |       3200 |  200
        9 | メカニカルキーボード K1 |        22800 |      24800 | 2000
       11 | 緑茶 500ml              |          140 |        150 |   10
       12 | メカニカルキーボード K1 |        22800 |      24800 | 2000
       13 | SQL 実践入門            |         3000 |       3200 |  200
       16 | SQL 実践入門            |         3000 |       3200 |  200
       17 | メカニカルキーボード K1 |        22800 |      24800 | 2000
       23 | 緑茶 500ml              |          140 |        150 |   10
       29 | 緑茶 500ml              |          140 |        150 |   10
       33 | 緑茶 500ml              |          140 |        150 |   10
(14 rows)
```

- 差額がプラスの行は、注文した後に値上げされた商品、マイナスの行は値下げされた商品です。
- 注文時点の単価を order_items に持っているのは、商品の価格が変わっても、過去の注文の金額が変わらないようにするためです（Phase 5 で扱う設計の論点）。

## Q3-1-15 ★★

```sql
SELECT p.name, p.price, r.label AS 価格帯
FROM products AS p
JOIN price_ranges AS r ON p.price BETWEEN r.min_price AND r.max_price
ORDER BY p.price;
```

実行結果:

```
              name              | price |     価格帯     
--------------------------------+-------+----------------
 緑茶 500ml                     |   150 | 1,000円未満
 果汁100%オレンジジュース       |   180 | 1,000円未満
 エナジードリンク 250ml         |   220 | 1,000円未満
 ドリップコーヒー 10袋          |   980 | 1,000円未満
 有線マウス W0                  |  1000 | 1,000〜2,999円
 ミネラルウォーター 2L 6本      |  1080 | 1,000〜2,999円
 USB-C ケーブル 1m              |  1280 | 1,000〜2,999円
 HDMI ケーブル 2m               |  1480 | 1,000〜2,999円
 USB-C ケーブル 2m              |  1580 | 1,000〜2,999円
 キーボード用パームレスト       |  1980 | 1,000〜2,999円
 Lightning - usb-c 変換ケーブル |  1980 | 1,000〜2,999円
 炭酸水 500ml 24本              |  2380 | 1,000〜2,999円
 USB ハブ 4ポート               |  2480 | 1,000〜2,999円
 Docker 入門 旧版               |  2600 | 1,000〜2,999円
 snake_case で書く Python       |  2800 | 1,000〜2,999円
 アルゴリズム図鑑               |  2980 | 1,000〜2,999円
 SQL 実践入門                   |  3200 | 3,000〜9,999円
 Web API 設計                   |  3500 | 3,000〜9,999円
 Java 設計パターン              |  3800 | 3,000〜9,999円
 ワイヤレスマウス M1            |  3980 | 3,000〜9,999円
 PostgreSQL 徹底解説            |  4800 | 3,000〜9,999円
 Web カメラ HD                  |  4980 | 3,000〜9,999円
 薄型キーボード L4              |  5000 | 3,000〜9,999円
 トラックボール TB              |  7980 | 3,000〜9,999円
 ゲーミングマウス G5            |  9800 | 3,000〜9,999円
 静音キーボード S2              |  9800 | 3,000〜9,999円
 テンキーレスキーボード T3      | 12800 | 10,000円以上
 ドッキングステーション         | 15800 | 10,000円以上
 モニターアーム                 | 19800 | 10,000円以上
 メカニカルキーボード K1        | 24800 | 10,000円以上
(30 rows)
```

- 30 行です。price_ranges の範囲は重なりも抜けもないので、どの商品もちょうど 1 つの価格帯と結合されます。

## Q3-1-16 ★★

```sql
SELECT r.label, count(*) AS 商品数
FROM price_ranges AS r
JOIN products AS p ON p.price BETWEEN r.min_price AND r.max_price
GROUP BY r.id
ORDER BY r.id;
```

実行結果:

```
     label      | 商品数 
----------------+--------
 1,000円未満    |      4
 1,000〜2,999円 |     12
 3,000〜9,999円 |     10
 10,000円以上   |      4
(4 rows)
```

- `GROUP BY r.id` でも、r.label は r.id（主キー）に関数従属するので SELECT に書けます。

## Q3-1-17 ★★

```sql
SELECT id, name, ordered_at
FROM orders
JOIN customers ON customers.id = orders.customer_id
WHERE customer_id = 2;
```

実行結果:

```
ERROR:  column reference "id" is ambiguous
LINE 1: SELECT id, name, ordered_at
               ^
```

- id は orders と customers の両方にあるので、どちらの id か決まらず、エラーになります（`column reference "id" is ambiguous`）。
- name は customers にしかなく、customer_id は orders にしかないので、エラーにはなりません。
- 直し方: テーブル名（または別名）を付けて、どちらの列かを明示します。

```sql
SELECT o.id, c.name, o.ordered_at
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE o.customer_id = 2;
```

実行結果:

```
 id |   name    |       ordered_at       
----+-----------+------------------------
  4 | 鈴木 花子 | 2025-02-03 08:20:00+09
 16 | 鈴木 花子 | 2025-06-09 18:15:00+09
 30 | 鈴木 花子 | 2025-11-16 20:50:00+09
 44 | 鈴木 花子 | 2026-03-12 13:05:00+09
 55 | 鈴木 花子 | 2026-06-01 12:05:00+09
(5 rows)
```

## Q3-1-18 ★★

```sql
SELECT oi.order_id, p.name
FROM order_items AS oi
JOIN products AS p USING (product_id);
```

実行結果:

```
ERROR:  column "product_id" specified in USING clause does not exist in right table
```

- `USING (product_id)` は、両方のテーブルに product_id という列がある場合にだけ使えます。products の列は id で、product_id はないのでエラーになります。
- 列の名前が違うときは、ON で書きます（`ON p.id = oi.product_id`）。

```sql
SELECT o.id, c.name
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE orders.id = 1;
```

実行結果:

```
ERROR:  invalid reference to FROM-clause entry for table "orders"
LINE 4: WHERE orders.id = 1;
              ^
HINT:  Perhaps you meant to reference the table alias "o".
```

- テーブルに別名を付けると、その SQL の中では、元のテーブル名（orders）で参照できなくなります（公式ドキュメント「Queries」の Table and Column Aliases）。`WHERE o.id = 1` と書きます。

## Q3-1-19 ★★

```sql
SELECT c.prefecture, sum(oi.quantity * oi.unit_price) AS 購入金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.prefecture
ORDER BY 購入金額 DESC;
```

実行結果:

```
 prefecture | 購入金額 
------------+----------
 東京都     |   387880
 大阪府     |   294600
 神奈川県   |   104620
 北海道     |    44180
 愛知県     |    32820
 福岡県     |    27660
 京都府     |     5720
(7 rows)
```

## Q3-1-20 ★★

```sql
SELECT st.prefecture, sum(s.quantity * s.unit_price) AS 売上金額
FROM sales AS s
JOIN stores AS st ON st.name = s.store
GROUP BY st.prefecture
ORDER BY st.prefecture;
```

実行結果:

```
 prefecture | 売上金額 
------------+----------
 大阪府     |    37394
 東京都     |    36678
 福岡県     |    14950
(3 rows)
```

- オンラインの売上は、stores に相手がないので、INNER JOIN で消えています。そのため、合計（89,022 円）は、sales 全体（132,396 円）からオンラインの売上（43,374 円）を引いた値になります。
- 東京都には渋谷店と新宿店がありますが、新宿店は売上がないので、東京都の金額は渋谷店の分だけです。

## Q3-1-21 ★★★

```sql
SELECT o.customer_id, count(*) AS 注文回数
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.customer_id
ORDER BY o.customer_id;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
           1 |       13
           2 |       11
           3 |        7
           4 |       10
           5 |        4
           6 |        7
           7 |       10
           8 |       12
           9 |        4
          10 |       10
          11 |        6
          12 |       18
          13 |        5
          14 |        3
          15 |        5
          16 |        2
          17 |       19
(17 rows)
```

- 2-2 の Q2-2-12 の注文回数（顧客 17 は 8 回）より、ずっと多くなっています。
- orders と order_items の結合で、注文 1 件が明細の数だけの行になっています（README の 6 節）。`count(*)` は、注文の件数ではなく、明細の行数を数えています。
- 直し方: 注文 id の種類の数を数えます（2-3）。

```sql
SELECT o.customer_id, count(DISTINCT o.id) AS 注文回数
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.customer_id
ORDER BY o.customer_id;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
           1 |        6
           2 |        5
           3 |        3
           4 |        4
           5 |        2
           6 |        4
           7 |        3
           8 |        5
           9 |        1
          10 |        4
          11 |        2
          12 |        6
          13 |        2
          14 |        1
          15 |        2
          16 |        2
          17 |        8
(17 rows)
```

- 注文回数だけが必要なら、そもそも order_items と結合する必要はありません（2-2 の Q2-2-12）。結合は、必要なテーブルだけにします。

## Q3-1-22 ★★★

```sql
SELECT p.category_id, sum(p.stock) AS 在庫数, sum(oi.quantity) AS 販売数量
FROM products AS p
JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY p.category_id
ORDER BY p.category_id;
```

実行結果:

```
 category_id | 在庫数 | 販売数量 
-------------+--------+----------
           2 |    432 |       24
           3 |    359 |       28
           4 |    747 |       26
           5 |   2040 |       34
           7 |    233 |       24
           9 |   7955 |       98
(6 rows)
```

商品だけで在庫数を合計した場合:

```sql
SELECT category_id, sum(stock) AS 在庫数
FROM products
GROUP BY category_id
ORDER BY category_id;
```

実行結果:

```
 category_id | 在庫数 
-------------+--------
           2 |     70
           3 |    102
           4 |    163
           5 |    390
           7 |     76
           9 |   1075
(6 rows)
```

- 誤答の在庫数は、商品だけで合計した値より、ずっと大きくなっています。
- products と order_items の結合で、商品 1 つが明細の数だけの行になります。そのたびに stock も繰り返されるので、同じ商品の在庫数が何回も足されています。
- 一度も売れていない商品（15、22、29、30）は、結合の相手がないので消え、在庫数に含まれません。
- 「多」の側（明細）を集計したい値と、「1」の側（商品）を集計したい値を、1 回の結合で同時に集計すると、このようにおかしくなります。それぞれを別に集計してから結合する方法は、3-4（FROM 句のサブクエリ）で扱います。

## Q3-1-23 ★★★

```sql
SELECT date_trunc('month', o.ordered_at)::date AS 月,
       c.name AS カテゴリ名,
       sum(oi.quantity * oi.unit_price) AS 販売金額
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
JOIN categories AS c ON c.id = p.category_id
WHERE o.status <> 'cancelled'
  AND o.ordered_at >= '2026-01-01'
GROUP BY 月, c.name
ORDER BY 月, c.name;
```

実行結果:

```
     月     | カテゴリ名 | 販売金額 
------------+------------+----------
 2026-01-01 | PC周辺機器 |    19800
 2026-01-01 | キーボード |    37600
 2026-01-01 | ケーブル   |     3960
 2026-01-01 | マウス     |    23580
 2026-01-01 | 技術書     |     9600
 2026-02-01 | PC周辺機器 |    51400
 2026-02-01 | ケーブル   |     1580
 2026-02-01 | マウス     |     3980
 2026-02-01 | 飲料       |      440
 2026-03-01 | PC周辺機器 |    15800
 2026-03-01 | ケーブル   |     2560
 2026-03-01 | マウス     |    19600
 2026-03-01 | 飲料       |      600
 2026-04-01 | PC周辺機器 |    15800
 2026-04-01 | ケーブル   |     7200
 2026-04-01 | マウス     |     7960
 2026-04-01 | 技術書     |     2800
 2026-04-01 | 飲料       |     2560
 2026-05-01 | PC周辺機器 |    23240
 2026-05-01 | キーボード |    67800
 2026-05-01 | ケーブル   |     7120
 2026-05-01 | 技術書     |     3800
 2026-05-01 | 飲料       |     5880
 2026-06-01 | キーボード |    32400
 2026-06-01 | ケーブル   |     7700
 2026-06-01 | マウス     |    15960
 2026-06-01 | 技術書     |     2800
 2026-06-01 | 飲料       |    13180
(28 rows)
```

- `GROUP BY 月` は、SELECT の別名でグループ化しています（2-4）。
- `ordered_at >= '2026-01-01'` の `'2026-01-01'` は、timestamptz として、セッションのタイムゾーン（Asia/Tokyo）の 2026-01-01 0 時と解釈されます（1-6）。

## Q3-1-24 ★★★

```sql
SELECT c.id, c.name,
       count(DISTINCT oi.product_id) AS 商品の種類,
       max(o.ordered_at) AS 最後の注文日時
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 商品の種類 |     最後の注文日時     
----+-------------+------------+------------------------
  1 | 山田 太郎   |          9 | 2026-05-02 11:20:00+09
  2 | 鈴木 花子   |          9 | 2026-06-01 12:05:00+09
  3 | 佐藤 健     |          6 | 2026-04-03 10:25:00+09
  4 | 高橋 美咲   |          7 | 2026-05-30 15:00:00+09
  5 | 田中 一郎   |          3 | 2026-04-18 21:10:00+09
  6 | 伊藤 さくら |          6 | 2026-05-16 07:55:00+09
  7 | 渡辺 翔     |          9 | 2026-06-12 09:40:00+09
  8 | 中村 由美   |          6 | 2026-06-07 20:10:00+09
  9 | 小林 大輔   |          4 | 2026-01-07 14:45:00+09
 10 | 加藤 愛     |          8 | 2026-06-23 21:50:00+09
 11 | 吉田 拓海   |          6 | 2026-05-23 22:15:00+09
 12 | 山本 真理   |         10 | 2026-02-14 20:00:00+09
 13 | 松本 蓮     |          4 | 2026-04-11 20:35:00+09
 14 | 井上 陽菜   |          3 | 2026-04-27 13:50:00+09
 15 | 佐藤 健     |          5 | 2026-06-18 18:30:00+09
 17 | 林 結衣     |         13 | 2026-06-29 10:15:00+09
(16 rows)
```

- 明細と結合して行が増えても、`count(DISTINCT ...)` と `max(...)` は、同じ値が何度出てきても結果が変わりません。行が増えることが問題になるのは、`count(*)` や `sum` です（Q3-1-21・22）。
- キャンセルしかしていない顧客（16）は、WHERE で注文がすべて除かれるので、結果に出ません。

## Q3-1-25 ★★★

```sql
SELECT p.name,
       count(*) AS 件数,
       sum((p.price - oi.unit_price) * oi.quantity) AS 差額の合計
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.unit_price < p.price
GROUP BY p.id
ORDER BY p.id;
```

実行結果:

```
          name           | 件数 | 差額の合計 
-------------------------+------+------------
 メカニカルキーボード K1 |    5 |      10000
 SQL 実践入門            |    3 |        800
 緑茶 500ml              |    6 |        270
(3 rows)
```

- 「現在の価格より安かった」は、注文した後に値上げされた商品です。`oi.unit_price < p.price` で絞っています。
- 商品名だけでグループ化すると、同じ名前の商品が別々にあった場合に合算されてしまうので、主キーの p.id でグループ化しています（今のデータでは、商品名の重複はありません）。
