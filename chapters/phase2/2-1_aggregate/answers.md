# 2-1 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q2-1-01 ★

```sql
SELECT count(*) AS 行数
FROM sales;
```

実行結果:

```
 行数 
------
  120
(1 row)
```

- 行数を数えるときは `count(*)` を使います。

## Q2-1-02 ★

```sql
SELECT sum(quantity) AS 数量の合計
FROM sales;
```

実行結果:

```
 数量の合計 
------------
        245
(1 row)
```

- quantity は integer なので、`sum` の結果は bigint になります（公式ドキュメント「Aggregate Functions」）。

## Q2-1-03 ★

```sql
SELECT sum(quantity * unit_price) AS 売上金額の合計
FROM sales;
```

実行結果:

```
 売上金額の合計 
----------------
         132396
(1 row)
```

- 集約関数の引数には式を書けます。行ごとに `quantity * unit_price` を計算してから、合計します。
- 典型的な誤答: `sum(quantity) * sum(unit_price)`。数量の合計と単価の合計を掛けても、売上金額にはなりません。

## Q2-1-04 ★

```sql
SELECT max(unit_price) AS 最高単価,
       min(unit_price) AS 最低単価
FROM sales;
```

実行結果:

```
 最高単価 | 最低単価 
----------+----------
     3800 |      120
(1 row)
```

## Q2-1-05 ★

```sql
SELECT min(sold_on) AS 最初の売上日,
       max(sold_on) AS 最後の売上日
FROM sales;
```

実行結果:

```
 最初の売上日 | 最後の売上日 
--------------+--------------
 2026-04-01   | 2026-06-30
(1 row)
```

- `min` / `max` は、日付にも使えます。結果の型は入力と同じ（date）です。

## Q2-1-06 ★

```sql
SELECT count(*) AS 全体の行数,
       count(staff) AS 担当者がいる行数
FROM sales;
```

実行結果:

```
 全体の行数 | 担当者がいる行数 
------------+------------------
        120 |               82
(1 row)
```

- `count(staff)` は、staff が NULL でない行だけを数えます。オンラインの売上（staff が NULL）が数えられていません。

## Q2-1-07 ★

```sql
SELECT count(discount) AS 記録あり,
       count(*) - count(discount) AS 記録なし
FROM sales;
```

実行結果:

```
 記録あり | 記録なし 
----------+----------
       50 |       70
(1 row)
```

```sql
SELECT count(discount) AS 記録あり,
       count(*) FILTER (WHERE discount IS NULL) AS 記録なし
FROM sales;
```

実行結果:

```
 記録あり | 記録なし 
----------+----------
       50 |       70
(1 row)
```

- `count(*) - count(列)` で、NULL の行数が求められます。
- 別解は、FILTER 句（README の 6 節）で「NULL の行」だけを数えています。
- 典型的な誤答: `count(discount IS NULL)`。`discount IS NULL` は true か false で、どちらも NULL ではないので、全体の行数（120）になります。

```sql
SELECT count(discount IS NULL) AS 記録なし
FROM sales;
```

実行結果:

```
 記録なし 
----------
      120
(1 row)
```

## Q2-1-08 ★

```sql
SELECT max(price) AS 最高値,
       min(price) AS 最低値,
       avg(price) AS 平均値
FROM products;
```

実行結果:

```
 最高値 | 最低値 |        平均値         
--------+--------+-----------------------
  24800 |    150 | 5173.0000000000000000
(1 row)
```

- `avg` の結果は numeric なので、小数点以下まで表示されます（Q2-1-19）。

## Q2-1-09 ★

```sql
SELECT sum(stock) AS 在庫数の合計
FROM products;
```

実行結果:

```
 在庫数の合計 
--------------
         1876
(1 row)
```

## Q2-1-10 ★

```sql
SELECT count(*) AS 件数,
       count(birth_date) AS 誕生日の登録あり
FROM customers;
```

実行結果:

```
 件数 | 誕生日の登録あり 
------+------------------
   20 |               16
(1 row)
```

- 誕生日が未登録（NULL）の 4 人は、`count(birth_date)` では数えられません。

## Q2-1-11 ★

```sql
SELECT count(*) AS 行数,
       sum(quantity) AS 数量の合計,
       sum(quantity * unit_price) AS 金額の合計
FROM order_items;
```

実行結果:

```
 行数 | 数量の合計 | 金額の合計 
------+------------+------------
  146 |        234 |    1025220
(1 row)
```

## Q2-1-12 ★

```sql
SELECT count(*) AS 件数,
       sum(quantity * unit_price) AS 売上金額の合計
FROM sales
WHERE store = '梅田店';
```

実行結果:

```
 件数 | 売上金額の合計 
------+----------------
   31 |          37394
(1 row)
```

- WHERE で残った行だけが、集約関数の入力になります。

## Q2-1-13 ★★

```sql
SELECT avg(discount) AS 平均1,
       avg(COALESCE(discount, 0)) AS 平均2
FROM sales;
```

実行結果:

```
        平均1         |        平均2        
----------------------+---------------------
 107.0000000000000000 | 44.5833333333333333
(1 row)
```

- `avg(discount)` は、NULL を無視します。discount が NULL でない 50 行だけの平均です。
- `avg(COALESCE(discount, 0))` は、NULL を 0 に置き換えてから平均するので、120 行すべての平均です。
- 値引きの合計（5,350）は同じで、割る行数（50 と 120）が違います。
- 「値引きの記録がある売上だけの平均」を知りたいなら平均1、「売上 1 件あたりの平均」を知りたいなら平均2 です。

## Q2-1-14 ★★

```sql
SELECT count(*) AS 全体,
       count(*) FILTER (WHERE store = '渋谷店') AS 渋谷店,
       count(*) FILTER (WHERE store = '梅田店') AS 梅田店,
       count(*) FILTER (WHERE store = '博多店') AS 博多店,
       count(*) FILTER (WHERE store = 'オンライン') AS オンライン
FROM sales;
```

実行結果:

```
 全体 | 渋谷店 | 梅田店 | 博多店 | オンライン 
------+--------+--------+--------+------------
  120 |     35 |     31 |     16 |         38
(1 row)
```

- FILTER は、その集約関数の入力だけを絞ります。全体の `count(*)` には影響しません。
- 4 店舗の件数を足すと、全体の件数と一致します。

## Q2-1-15 ★★

```sql
SELECT count(*) AS 全体,
       count(CASE WHEN store = '渋谷店' THEN 1 END) AS 渋谷店,
       count(CASE WHEN store = '梅田店' THEN 1 END) AS 梅田店,
       count(CASE WHEN store = '博多店' THEN 1 END) AS 博多店,
       count(CASE WHEN store = 'オンライン' THEN 1 END) AS オンライン
FROM sales;
```

実行結果:

```
 全体 | 渋谷店 | 梅田店 | 博多店 | オンライン 
------+--------+--------+--------+------------
  120 |     35 |     31 |     16 |         38
(1 row)
```

```sql
SELECT count(*) AS 全体,
       sum(CASE WHEN store = '渋谷店' THEN 1 ELSE 0 END) AS 渋谷店,
       sum(CASE WHEN store = '梅田店' THEN 1 ELSE 0 END) AS 梅田店,
       sum(CASE WHEN store = '博多店' THEN 1 ELSE 0 END) AS 博多店,
       sum(CASE WHEN store = 'オンライン' THEN 1 ELSE 0 END) AS オンライン
FROM sales;
```

実行結果:

```
 全体 | 渋谷店 | 梅田店 | 博多店 | オンライン 
------+--------+--------+--------+------------
  120 |     35 |     31 |     16 |         38
(1 row)
```

- 解答: 条件に合わない行は、ELSE がないので CASE が NULL になり、count で数えられません。
- 別解: 条件に合う行を 1、合わない行を 0 にして足しています。
- 典型的な誤答: `count(CASE WHEN store = '渋谷店' THEN 1 ELSE 0 END)`。0 は NULL ではないので、すべての行が数えられて 120 になります。

```sql
SELECT count(CASE WHEN store = '渋谷店' THEN 1 ELSE 0 END) AS 渋谷店
FROM sales;
```

実行結果:

```
 渋谷店 
--------
    120
(1 row)
```

## Q2-1-16 ★★

```sql
SELECT sum(quantity * unit_price) FILTER (WHERE payment = 'cash') AS 現金,
       sum(quantity * unit_price) FILTER (WHERE payment = 'card') AS カード,
       sum(quantity * unit_price) FILTER (WHERE payment = 'qr') AS "QR"
FROM sales;
```

実行結果:

```
 現金  | カード |  QR   
-------+--------+-------
 42014 |  67616 | 22766
(1 row)
```

```sql
SELECT sum(CASE WHEN payment = 'cash' THEN quantity * unit_price END) AS 現金,
       sum(CASE WHEN payment = 'card' THEN quantity * unit_price END) AS カード,
       sum(CASE WHEN payment = 'qr' THEN quantity * unit_price END) AS "QR"
FROM sales;
```

実行結果:

```
 現金  | カード |  QR   
-------+--------+-------
 42014 |  67616 | 22766
(1 row)
```

- FILTER は `count` 以外の集約関数にも付けられます。
- 別解の CASE は、条件に合わない行で NULL になり、sum で無視されます。
- 3 列を足すと、Q2-1-03 の合計（132,396）と一致します。
- 別名の `"QR"` は、ダブルクォートで囲まないと小文字の `qr` で表示されます（1-1）。

## Q2-1-17 ★★

```sql
SELECT count(*) AS 件数, sum(quantity) AS 数量の合計, max(unit_price) AS 最高単価
FROM sales
WHERE store = '新宿店';
```

実行結果:

```
 件数 | 数量の合計 | 最高単価 
------+------------+----------
    0 |     (null) |   (null)
(1 row)
```

- 新宿店の売上は 1 件もないので、集約関数の入力が 0 行になります。
- 入力が 0 行のとき、`count` は 0 を返し、それ以外の集約関数は NULL を返します。`sum` も 0 ではなく NULL です（公式ドキュメント「Aggregate Functions」）。
- 行が 0 件になるのではなく、結果は 1 行返ることにも注意してください。

直した SQL:

```sql
SELECT count(*) AS 件数, COALESCE(sum(quantity), 0) AS 数量の合計, max(unit_price) AS 最高単価
FROM sales
WHERE store = '新宿店';
```

実行結果:

```
 件数 | 数量の合計 | 最高単価 
------+------------+----------
    0 |          0 |   (null)
(1 row)
```

- 最高単価は、0 に置き換えると「単価 0 円の売上があった」と読めてしまうので、NULL のままにしています。

## Q2-1-18 ★★

```sql
SELECT COALESCE(sum(quantity), 0) AS 販売数量の合計
FROM order_items
WHERE product_id = 15;
```

実行結果:

```
 販売数量の合計 
----------------
              0
(1 row)
```

- `COALESCE` を付けないと、結果は NULL になります（Q2-1-17 と同じ理由）。
- 典型的な誤答: `sum(COALESCE(quantity, 0))`。入力の行が 0 行なので、中で NULL を置き換えても、sum の結果は NULL のままです。COALESCE は、sum の結果に対して使います。

```sql
SELECT sum(COALESCE(quantity, 0)) AS 販売数量の合計
FROM order_items
WHERE product_id = 15;
```

実行結果:

```
 販売数量の合計 
----------------
         (null)
(1 row)
```

## Q2-1-19 ★★

```sql
SELECT avg(unit_price) AS 平均単価,
       round(avg(unit_price)) AS 平均単価_整数
FROM sales;
```

実行結果:

```
       平均単価       | 平均単価_整数 
----------------------+---------------
 721.2166666666666667 |           721
(1 row)
```

- unit_price は integer ですが、`avg(integer)` の結果の型は numeric です（公式ドキュメント「Aggregate Functions」）。割り切れないので、小数点以下が表示されます。
- `round(numeric)` は、小数点以下を四捨五入します（1-6）。

## Q2-1-20 ★★

```sql
SELECT sum(quantity * unit_price - discount) AS 値引き後の合計
FROM sales;
```

実行結果:

```
 値引き後の合計 
----------------
          61314
(1 row)
```

- Q2-1-03 の値引き前の合計（132,396）の半分以下になっています。値引き額の合計（5,350）を引いただけにしては、小さすぎます。
- discount が NULL の行では、`quantity * unit_price - discount` が NULL になります。sum は NULL を無視するので、その 70 行の金額が合計から抜け落ちています。
- エラーにならないので、気付きにくい誤りです。

正しい合計:

```sql
SELECT sum(quantity * unit_price - COALESCE(discount, 0)) AS 値引き後の合計
FROM sales;
```

実行結果:

```
 値引き後の合計 
----------------
         127046
(1 row)
```

```sql
SELECT sum(quantity * unit_price) - COALESCE(sum(discount), 0) AS 値引き後の合計
FROM sales;
```

実行結果:

```
 値引き後の合計 
----------------
         127046
(1 row)
```

- 別解は、値引き前の合計から値引きの合計を引いています。値引きの記録が 1 件もないと `sum(discount)` が NULL になるので、COALESCE を付けています。

## Q2-1-21 ★★

```sql
SELECT count(*) AS 全体,
       count(*) FILTER (WHERE status = 'pending') AS pending,
       count(*) FILTER (WHERE status = 'shipped') AS shipped,
       count(*) FILTER (WHERE status = 'delivered') AS delivered,
       count(*) FILTER (WHERE status = 'cancelled') AS cancelled
FROM orders;
```

実行結果:

```
 全体 | pending | shipped | delivered | cancelled 
------+---------+---------+-----------+-----------
   60 |       7 |       6 |        40 |         7
(1 row)
```

- Q2-1-15 と同じように、CASE で書くこともできます。
- ステータスごとに 1 行ずつ出す書き方（GROUP BY）は、2-2 で扱います。

## Q2-1-22 ★★

```sql
SELECT avg(stock) AS 平均1,
       avg(NULLIF(stock, 0)) AS 平均2
FROM products;
```

実行結果:

```
        平均1        |        平均2        
---------------------+---------------------
 62.5333333333333333 | 69.4814814814814815
(1 row)
```

- `NULLIF(stock, 0)` は、stock が 0 のときに NULL を返します（1-3）。
- avg は NULL を無視するので、平均2 は「在庫が 0 の 3 商品を除いた、在庫がある商品だけの平均」になります。
- 平均1 は、30 商品すべての平均です。

## Q2-1-23 ★★★

```sql
SELECT sum(stock) / count(*) AS 平均1, avg(stock) AS 平均2
FROM products;
```

実行結果:

```
 平均1 |        平均2        
-------+---------------------
    62 | 62.5333333333333333
(1 row)
```

- `sum(integer)` は bigint、`count(*)` も bigint です（公式ドキュメント「Aggregate Functions」）。
- bigint どうしの割り算は、小数点以下が切り捨てられます（1-5）。そのため、平均1 は 62 になります。
- `avg(integer)` の結果は numeric なので、小数点以下まで計算されます。

`sum` と `count` で同じ値を出すには、どちらかを numeric に変換してから割ります。

```sql
SELECT sum(stock)::numeric / count(*) AS 平均
FROM products;
```

実行結果:

```
        平均         
---------------------
 62.5333333333333333
(1 row)
```

```sql
SELECT sum(stock) / count(*)::numeric AS 平均
FROM products;
```

実行結果:

```
        平均         
---------------------
 62.5333333333333333
(1 row)
```

- 別解のように、`count(*)` の側を numeric にしても同じ値になります。

## Q2-1-24 ★★★

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額の合計
FROM sales;
```

実行結果:

```
ERROR:  column "sales.store" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT store, sum(quantity * unit_price) AS 売上金額の合計
               ^
```

- 集約関数を使うと、GROUP BY がなくても、テーブル全体が 1 つのグループになります。結果は 1 行です。
- その 1 行に対して store を表示しようとしても、120 行の store のうち、どれを出すかが決まりません。
- そのため、グループ化していない列は、集約関数の中でしか参照できません（公式ドキュメント「SELECT」の GROUP BY 句の説明）。
- 店舗ごとに合計を出すには、`GROUP BY store` を使います（2-2）。

## Q2-1-25 ★★★

```sql
SELECT name, max(price) FROM products;
```

実行結果:

```
ERROR:  column "products.name" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT name, max(price) FROM products;
               ^
```

- Q2-1-24 と同じ理由です。`max(price)` で結果が 1 行になるので、30 商品の name のどれを出すかが決まりません。
- 「最大値を持つ行の、ほかの列」は、集約関数だけでは取り出せません。

集約関数を使わずに求める方法:

```sql
SELECT name, price
FROM products
ORDER BY price DESC
LIMIT 1;
```

実行結果:

```
          name           | price 
-------------------------+-------
 メカニカルキーボード K1 | 24800
(1 row)
```

- 価格の高い順に並べて、先頭の 1 行を取ります（1-4）。
- 最高価格の商品が 2 つ以上ある場合、`LIMIT 1` ではどちらか 1 つしか出ず、どちらが出るかも決まりません。今のデータでは、24,800 円の商品は 1 つだけです。
- 同じ価格の商品をすべて出す方法（サブクエリ）は、3-4 で扱います。

## Q2-1-26 ★★★

```sql
SELECT count(*) AS 全体,
       count(*) FILTER (WHERE discount > 0) AS 値引きあり,
       count(*) FILTER (WHERE discount = 0) AS 値引き0,
       count(*) FILTER (WHERE discount IS NULL) AS 記録なし,
       round(avg(discount) FILTER (WHERE discount > 0)) AS 値引きありの平均
FROM sales;
```

実行結果:

```
 全体 | 値引きあり | 値引き0 | 記録なし | 値引きありの平均 
------+------------+---------+----------+------------------
  120 |         31 |      19 |       70 |              173
(1 row)
```

- 31 + 19 + 70 = 120 で、全体の件数と一致します。
- `discount > 0` も `discount = 0` も、discount が NULL の行では NULL になり、true にはなりません（1-3）。そのため、NULL の行は `IS NULL` で数える必要があります。
- 「値引きありの平均」の `round` は、FILTER を付けた集約関数の結果に対して使っています。FILTER は集約関数に付けるものなので、`round(...)` の後ろには書けません。

```sql
SELECT round(avg(discount)) FILTER (WHERE discount > 0) AS 値引きありの平均
FROM sales;
```

実行結果:

```
ERROR:  FILTER specified, but round is not an aggregate function
LINE 1: SELECT round(avg(discount)) FILTER (WHERE discount > 0) AS ...
               ^
```

- `avg(discount) FILTER (WHERE discount > 0)` は、値引き額 0 の行を平均から除いています。Q2-1-13 の平均1（107）より大きくなるのは、そのためです。
