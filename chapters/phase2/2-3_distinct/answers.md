# 2-3 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q2-3-01 ★

```sql
SELECT DISTINCT prefecture
FROM customers;
```

実行結果:

```
 prefecture 
------------
 神奈川県
 沖縄県
 福岡県
 大阪府
 東京都
 北海道
 愛知県
 京都府
(8 rows)
```

```sql
SELECT prefecture
FROM customers
GROUP BY prefecture;
```

実行結果:

```
 prefecture 
------------
 神奈川県
 沖縄県
 福岡県
 大阪府
 東京都
 北海道
 愛知県
 京都府
(8 rows)
```

- 別解のように、集約関数を使わない GROUP BY でも同じ結果になります（README の 4 節）。

## Q2-3-02 ★

```sql
SELECT DISTINCT customer_id
FROM orders
ORDER BY customer_id;
```

実行結果:

```
 customer_id 
-------------
           1
           2
           3
           4
           5
           6
           7
           8
           9
          10
          11
          12
          13
          14
          15
          16
          17
(17 rows)
```

- 17 人です。注文が 1 回もない顧客 18〜20 は、orders に行がないので出ません。

## Q2-3-03 ★

```sql
SELECT count(DISTINCT product_id) AS 商品の種類
FROM order_items;
```

実行結果:

```
 商品の種類 
------------
         26
(1 row)
```

- `count(product_id)` と書くと、明細の行数（146）になります。同じ商品が何度も注文されているからです。

## Q2-3-04 ★

```sql
SELECT DISTINCT store, category
FROM sales
ORDER BY store, category;
```

実行結果:

```
   store    | category 
------------+----------
 オンライン | 書籍
 オンライン | 雑貨
 オンライン | 食品
 オンライン | 飲料
 博多店     | 雑貨
 博多店     | 食品
 博多店     | 飲料
 梅田店     | 書籍
 梅田店     | 雑貨
 梅田店     | 食品
 梅田店     | 飲料
 渋谷店     | 書籍
 渋谷店     | 雑貨
 渋谷店     | 食品
 渋谷店     | 飲料
(15 rows)
```

- DISTINCT は、store と category の組み合わせの重複を除きます。
- 博多店・書籍の組み合わせはデータにないので、15 行です（2-2 の Q2-2-13 と同じ組み合わせ）。

## Q2-3-05 ★

```sql
SELECT count(DISTINCT sold_on) AS 売上のあった日数
FROM sales;
```

実行結果:

```
 売上のあった日数 
------------------
               64
(1 row)
```

- 2026-04-01〜06-30 の 91 日のうち、売上のあった日は 64 日です。

## Q2-3-06 ★★

```sql
SELECT DISTINCT EXTRACT(year FROM birth_date) AS 誕生年
FROM customers
ORDER BY 誕生年;
```

実行結果:

```
 誕生年 
--------
   1968
   1975
   1978
   1981
   1983
   1985
   1988
   1989
   1990
   1992
   1994
   1995
   1997
   1999
   2000
   2001
 (null)
(17 rows)
```

```sql
SELECT count(DISTINCT EXTRACT(year FROM birth_date)) AS 誕生年の種類
FROM customers;
```

実行結果:

```
 誕生年の種類 
--------------
           16
(1 row)
```

- DISTINCT の結果は 17 行で、そのうち 1 行が NULL です。DISTINCT では NULL どうしは等しいとみなされるので、誕生日が未登録の 4 人は NULL の 1 行にまとまります。
- `count(DISTINCT 式)` は、NULL でない値の種類の数です（公式ドキュメント「Aggregate Expressions」）。NULL を数えないので 16 になり、行数と 1 つずれます。

## Q2-3-07 ★★

```sql
SELECT store,
       count(DISTINCT item) AS 品名の種類,
       count(DISTINCT staff) AS 担当者の人数
FROM sales
GROUP BY store
ORDER BY store;
```

実行結果:

```
   store    | 品名の種類 | 担当者の人数 
------------+------------+--------------
 オンライン |         13 |            0
 博多店     |          8 |            1
 梅田店     |         13 |            2
 渋谷店     |         12 |            3
(4 rows)
```

- オンラインは staff がすべて NULL なので、担当者の人数は 0 です。
- 典型的な誤答: `count(staff)`。担当者の人数ではなく、担当者が記録された行数になります（渋谷店なら 35）。

## Q2-3-08 ★★

```sql
SELECT DISTINCT customer_id, status
FROM orders
ORDER BY customer_id, status;
```

実行結果:

```
 customer_id |  status   
-------------+-----------
           1 | cancelled
           1 | delivered
           1 | shipped
           2 | delivered
           2 | pending
           3 | delivered
           4 | delivered
           4 | pending
           5 | delivered
           5 | shipped
           6 | delivered
           6 | shipped
           7 | delivered
           7 | pending
           8 | cancelled
           8 | delivered
           8 | pending
           9 | delivered
          10 | cancelled
          10 | delivered
          10 | pending
          11 | delivered
          11 | shipped
          12 | cancelled
          12 | delivered
          13 | delivered
          14 | shipped
          15 | delivered
          15 | pending
          16 | cancelled
          17 | cancelled
          17 | delivered
          17 | pending
          17 | shipped
(34 rows)
```

```sql
SELECT customer_id, status
FROM orders
GROUP BY customer_id, status
ORDER BY customer_id, status;
```

実行結果:

```
 customer_id |  status   
-------------+-----------
           1 | cancelled
           1 | delivered
           1 | shipped
           2 | delivered
           2 | pending
           3 | delivered
           4 | delivered
           4 | pending
           5 | delivered
           5 | shipped
           6 | delivered
           6 | shipped
           7 | delivered
           7 | pending
           8 | cancelled
           8 | delivered
           8 | pending
           9 | delivered
          10 | cancelled
          10 | delivered
          10 | pending
          11 | delivered
          11 | shipped
          12 | cancelled
          12 | delivered
          13 | delivered
          14 | shipped
          15 | delivered
          15 | pending
          16 | cancelled
          17 | cancelled
          17 | delivered
          17 | pending
          17 | shipped
(34 rows)
```

- 2 つの結果は同じです。

## Q2-3-09 ★★

```sql
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at, status
FROM orders
ORDER BY customer_id, ordered_at DESC;
```

実行結果:

```
 customer_id | id |       ordered_at       |  status   
-------------+----+------------------------+-----------
           1 | 50 | 2026-05-02 11:20:00+09 | shipped
           2 | 55 | 2026-06-01 12:05:00+09 | pending
           3 | 46 | 2026-04-03 10:25:00+09 | delivered
           4 | 54 | 2026-05-30 15:00:00+09 | pending
           5 | 48 | 2026-04-18 21:10:00+09 | shipped
           6 | 52 | 2026-05-16 07:55:00+09 | shipped
           7 | 57 | 2026-06-12 09:40:00+09 | pending
           8 | 56 | 2026-06-07 20:10:00+09 | pending
           9 | 36 | 2026-01-07 14:45:00+09 | delivered
          10 | 59 | 2026-06-23 21:50:00+09 | pending
          11 | 53 | 2026-05-23 22:15:00+09 | shipped
          12 | 40 | 2026-02-14 20:00:00+09 | delivered
          13 | 47 | 2026-04-11 20:35:00+09 | delivered
          14 | 49 | 2026-04-27 13:50:00+09 | shipped
          15 | 58 | 2026-06-18 18:30:00+09 | pending
          16 | 31 | 2025-11-28 23:40:00+09 | cancelled
          17 | 60 | 2026-06-29 10:15:00+09 | pending
(17 rows)
```

- ORDER BY の先頭に DISTINCT ON と同じ customer_id を書き、その後ろの `ordered_at DESC` で、顧客ごとに新しい注文が先頭になるようにしています。
- DISTINCT ON は、顧客ごとの先頭の 1 行だけを残します。
- 顧客 12 の行は、実行するたびに変わる可能性があります（Q2-3-14）。

## Q2-3-10 ★★

```sql
SELECT DISTINCT ON (category_id) category_id, name, price
FROM products
ORDER BY category_id, price;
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

- 今のデータでは、どのカテゴリにも最安値の商品は 1 つだけです。最安値の商品が 2 つあるカテゴリがあると、どちらが残るかは決まりません（Q2-3-14）。
- 典型的な誤答: 次の SQL は、name がグループ化されていないのでエラーになります（2-2）。最小値を持つ行のほかの列は、集約関数だけでは取り出せません。

```sql
SELECT category_id, name, min(price)
FROM products
GROUP BY category_id;
```

実行結果:

```
ERROR:  column "products.name" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT category_id, name, min(price)
                            ^
```

## Q2-3-11 ★★

```sql
SELECT store, string_agg(DISTINCT staff, '、' ORDER BY staff) AS 担当者
FROM sales
GROUP BY store
ORDER BY store;
```

実行結果:

```
   store    |      担当者      
------------+------------------
 オンライン | (null)
 博多店     | 工藤
 梅田店     | 岡本、菊地
 渋谷店     | 上田、石川、青木
(4 rows)
```

- DISTINCT を付けないと、同じ名前が売上の件数だけ繰り返されます。
- DISTINCT と ORDER BY を一緒に使うときは、ORDER BY に書けるのは DISTINCT の対象の列（ここでは staff）だけです（公式ドキュメント「Aggregate Expressions」）。
- 名前の並び順は、文字列の照合順序で決まります（1-4）。

## Q2-3-12 ★★

```sql
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at
FROM orders
ORDER BY ordered_at DESC;
```

実行結果:

```
ERROR:  SELECT DISTINCT ON expressions must match initial ORDER BY expressions
LINE 1: SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at
                            ^
```

- DISTINCT ON の式は、ORDER BY の先頭の式と一致していなければなりません（公式ドキュメント「SELECT」の DISTINCT 句の説明）。ORDER BY の先頭が ordered_at なので、エラーになります。
- 直し方: ORDER BY の先頭に customer_id を書き、その後ろに ordered_at DESC を書きます（Q2-3-09）。
- 「最新の注文から順に並べたい」場合でも、DISTINCT ON を使う SQL では、先に customer_id で並べる必要があります。結果を注文日時の順に並べ直す方法（サブクエリ）は、3-4 で扱います。

## Q2-3-13 ★★

```sql
SELECT DISTINCT prefecture
FROM customers
ORDER BY registered_at;
```

実行結果:

```
ERROR:  for SELECT DISTINCT, ORDER BY expressions must appear in select list
LINE 3: ORDER BY registered_at;
                 ^
```

- DISTINCT で 1 行にまとめられた都道府県には、registered_at の値が複数あります。たとえば東京都には 6 人の顧客がいて、登録日時も 6 通りあります。どの値で並べればよいかが決まらないので、エラーになります。
- SELECT DISTINCT では、ORDER BY に書く式は SELECT の列にも書く必要があります（エラーメッセージの内容）。

## Q2-3-14 ★★★

まず、Q2-3-09 の実行結果で、customer_id が 12 の行を見てください。次に、顧客 12 の注文の一覧を表示します。

```sql
SELECT id, ordered_at, status
FROM orders
WHERE customer_id = 12
ORDER BY ordered_at;
```

実行結果:

```
 id |       ordered_at       |  status   
----+------------------------+-----------
  5 | 2025-02-11 22:47:00+09 | delivered
 13 | 2025-05-06 14:25:00+09 | delivered
 23 | 2025-09-13 11:30:00+09 | delivered
 32 | 2025-12-03 12:20:00+09 | cancelled
 39 | 2026-02-14 20:00:00+09 | delivered
 40 | 2026-02-14 20:00:00+09 | delivered
(6 rows)
```

- 注文 39 と 40 は、注文日時が同じです。`ORDER BY customer_id, ordered_at DESC` では、この 2 行の順序が決まりません。
- DISTINCT ON は、並べた後の先頭の 1 行を残します。先頭がどちらになるかが決まらないので、残る行も決まりません。今回は片方が残りましたが、データの量や実行計画が変われば、もう片方が残ることがあり得ます（公式ドキュメント「Queries」の DISTINCT の節）。

直した SQL:

```sql
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at, status
FROM orders
ORDER BY customer_id, ordered_at DESC, id DESC;
```

実行結果:

```
 customer_id | id |       ordered_at       |  status   
-------------+----+------------------------+-----------
           1 | 50 | 2026-05-02 11:20:00+09 | shipped
           2 | 55 | 2026-06-01 12:05:00+09 | pending
           3 | 46 | 2026-04-03 10:25:00+09 | delivered
           4 | 54 | 2026-05-30 15:00:00+09 | pending
           5 | 48 | 2026-04-18 21:10:00+09 | shipped
           6 | 52 | 2026-05-16 07:55:00+09 | shipped
           7 | 57 | 2026-06-12 09:40:00+09 | pending
           8 | 56 | 2026-06-07 20:10:00+09 | pending
           9 | 36 | 2026-01-07 14:45:00+09 | delivered
          10 | 59 | 2026-06-23 21:50:00+09 | pending
          11 | 53 | 2026-05-23 22:15:00+09 | shipped
          12 | 40 | 2026-02-14 20:00:00+09 | delivered
          13 | 47 | 2026-04-11 20:35:00+09 | delivered
          14 | 49 | 2026-04-27 13:50:00+09 | shipped
          15 | 58 | 2026-06-18 18:30:00+09 | pending
          16 | 31 | 2025-11-28 23:40:00+09 | cancelled
          17 | 60 | 2026-06-29 10:15:00+09 | pending
(17 rows)
```

- 並べ替えのキーの最後に `id DESC` を加えました。id は主キーで重複しないので、顧客ごとの行の順序が 1 つに決まり、残る行も決まります。
- 顧客 12 は、注文 40 が残ります。

## Q2-3-15 ★★★

```sql
SELECT DISTINCT (customer_id), status
FROM orders
ORDER BY customer_id, status;
```

実行結果:

```
 customer_id |  status   
-------------+-----------
           1 | cancelled
           1 | delivered
           1 | shipped
           2 | delivered
           2 | pending
           3 | delivered
           4 | delivered
           4 | pending
           5 | delivered
           5 | shipped
           6 | delivered
           6 | shipped
           7 | delivered
           7 | pending
           8 | cancelled
           8 | delivered
           8 | pending
           9 | delivered
          10 | cancelled
          10 | delivered
          10 | pending
          11 | delivered
          11 | shipped
          12 | cancelled
          12 | delivered
          13 | delivered
          14 | shipped
          15 | delivered
          15 | pending
          16 | cancelled
          17 | cancelled
          17 | delivered
          17 | pending
          17 | shipped
(34 rows)
```

```sql
SELECT DISTINCT customer_id, status
FROM orders
ORDER BY customer_id, status;
```

実行結果:

```
 customer_id |  status   
-------------+-----------
           1 | cancelled
           1 | delivered
           1 | shipped
           2 | delivered
           2 | pending
           3 | delivered
           4 | delivered
           4 | pending
           5 | delivered
           5 | shipped
           6 | delivered
           6 | shipped
           7 | delivered
           7 | pending
           8 | cancelled
           8 | delivered
           8 | pending
           9 | delivered
          10 | cancelled
          10 | delivered
          10 | pending
          11 | delivered
          11 | shipped
          12 | cancelled
          12 | delivered
          13 | delivered
          14 | shipped
          15 | delivered
          15 | pending
          16 | cancelled
          17 | cancelled
          17 | delivered
          17 | pending
          17 | shipped
(34 rows)
```

- 2 つの結果は同じです。括弧は、式 `customer_id` を囲んでいるだけで、DISTINCT の対象を customer_id に限る意味はありません。DISTINCT は、いつも行全体に効きます。
- 「customer_id だけで重複を除き、status は 1 つ出したい」なら、`DISTINCT ON (customer_id)` を使い、どの status を残すかを ORDER BY で決めます。DISTINCT ON の括弧は構文の一部です。
