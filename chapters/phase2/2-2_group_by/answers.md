# 2-2 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q2-2-01 ★

```sql
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store;
```

実行結果:

```
   store    | 件数 
------------+------
 博多店     |   16
 オンライン |   38
 梅田店     |   31
 渋谷店     |   35
(4 rows)
```

- 並び順を指定していないので、行の順序は環境によって変わることがあります。

## Q2-2-02 ★

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY sum(quantity * unit_price) DESC;
```

実行結果:

```
   store    | 売上金額 
------------+----------
 オンライン |    43374
 梅田店     |    37394
 渋谷店     |    36678
 博多店     |    14950
(4 rows)
```

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY 売上金額 DESC;
```

実行結果:

```
   store    | 売上金額 
------------+----------
 オンライン |    43374
 梅田店     |    37394
 渋谷店     |    36678
 博多店     |    14950
(4 rows)
```

- ORDER BY には集約関数を書けます。別解のように、SELECT で付けた別名でも並べられます（別名を使える場所は 2-4 で扱います）。

## Q2-2-03 ★

```sql
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY category;
```

実行結果:

```
 category | 数量 
----------+------
 食品     |   91
 書籍     |   27
 雑貨     |   33
 飲料     |   94
(4 rows)
```

## Q2-2-04 ★

```sql
SELECT payment, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY payment;
```

実行結果:

```
 payment | 件数 | 売上金額 
---------+------+----------
 cash    |   33 |    42014
 card    |   64 |    67616
 qr      |   23 |    22766
(3 rows)
```

- 1 つの GROUP BY に対して、集約関数をいくつでも並べられます。

## Q2-2-05 ★

```sql
SELECT item, sum(quantity) AS 数量
FROM sales
GROUP BY item
ORDER BY sum(quantity) DESC;
```

実行結果:

```
        item         | 数量 
---------------------+------
 炭酸水 500ml        |   35
 コーヒー 缶         |   30
 おにぎり 鮭         |   27
 弁当 幕の内         |   26
 カップ麺            |   21
 オレンジジュース 1L |   17
 サンドイッチ        |   17
 ノート A5           |   14
 週刊誌              |   13
 緑茶 500ml          |   12
 イヤホン            |   10
 技術書              |    8
 モバイルバッテリー  |    7
 文庫本              |    6
 ボールペン          |    2
(15 rows)
```

- 今のデータでは、数量の合計が同じ品名はありません。同じ数量の品名があると、その間の順序は決まりません（1-4）。

## Q2-2-06 ★

```sql
SELECT sold_on, count(*) AS 件数
FROM sales
GROUP BY sold_on
ORDER BY sold_on;
```

実行結果:

```
  sold_on   | 件数 
------------+------
 2026-04-01 |    2
 2026-04-02 |    1
 2026-04-03 |    1
 2026-04-04 |    2
 2026-04-05 |    1
 2026-04-06 |    1
 2026-04-07 |    2
 2026-04-08 |    1
 2026-04-12 |    2
 2026-04-13 |    2
 2026-04-15 |    2
 2026-04-16 |    1
 2026-04-17 |    1
 2026-04-18 |    3
 2026-04-19 |    1
 2026-04-21 |    1
 2026-04-22 |    2
 2026-04-23 |    1
 2026-04-25 |    2
 2026-04-26 |    2
 2026-04-27 |    4
 2026-05-01 |    2
 2026-05-03 |    3
 2026-05-04 |    2
 2026-05-06 |    1
 2026-05-07 |    1
 2026-05-08 |    2
 2026-05-09 |    1
 2026-05-10 |    3
 2026-05-11 |    1
 2026-05-14 |    3
 2026-05-15 |    1
 2026-05-16 |    5
 2026-05-19 |    2
 2026-05-20 |    1
 2026-05-21 |    2
 2026-05-22 |    1
 2026-05-25 |    2
 2026-05-26 |    2
 2026-05-28 |    1
 2026-05-30 |    2
 2026-05-31 |    3
 2026-06-02 |    1
 2026-06-04 |    3
 2026-06-05 |    2
 2026-06-07 |    3
 2026-06-08 |    2
 2026-06-09 |    4
 2026-06-10 |    2
 2026-06-13 |    1
 2026-06-14 |    1
 2026-06-15 |    2
 2026-06-16 |    2
 2026-06-17 |    5
 2026-06-20 |    1
 2026-06-21 |    1
 2026-06-22 |    1
 2026-06-23 |    1
 2026-06-24 |    1
 2026-06-25 |    2
 2026-06-26 |    3
 2026-06-27 |    1
 2026-06-28 |    1
 2026-06-30 |    4
(64 rows)
```

- 91 日のうち、売上のあった日だけが出ます。売上のない日の行は出ません。

## Q2-2-07 ★

```sql
SELECT prefecture, count(*) AS 顧客数
FROM customers
GROUP BY prefecture
ORDER BY count(*) DESC, prefecture;
```

実行結果:

```
 prefecture | 顧客数 
------------+--------
 東京都     |      6
 大阪府     |      4
 神奈川県   |      3
 愛知県     |      2
 福岡県     |      2
 京都府     |      1
 北海道     |      1
 沖縄県     |      1
(8 rows)
```

- 2 つ目の並べ替えのキーに prefecture を指定して、同じ人数の都道府県の順序を決めています。
- prefecture の並び順は、文字列の照合順序によって決まります（1-4）。

## Q2-2-08 ★

```sql
SELECT status, count(*) AS 件数
FROM orders
GROUP BY status;
```

実行結果:

```
  status   | 件数 
-----------+------
 pending   |    7
 shipped   |    6
 cancelled |    7
 delivered |   40
(4 rows)
```

- 2-1 の Q2-1-21 は、ステータスを列に並べて 1 行で出しました。GROUP BY では、ステータスごとに 1 行ずつ出ます。
- GROUP BY なら、ステータスの種類が増えても SQL を変えずに済みます。FILTER の書き方は、列にする値を SQL に書く必要があります。

## Q2-2-09 ★

```sql
SELECT category_id, count(*) AS 商品数, round(avg(price)) AS 平均価格
FROM products
GROUP BY category_id
ORDER BY category_id;
```

実行結果:

```
 category_id | 商品数 | 平均価格 
-------------+--------+----------
           2 |      4 |    10765
           3 |      5 |    10876
           4 |      4 |     5690
           5 |      4 |     1580
           7 |      7 |     3383
           9 |      6 |      832
(6 rows)
```

- 商品のないカテゴリ（1 家電、6 書籍、8 食品、10 菓子）の行は出ません。商品数 0 のカテゴリも含めて出す方法（外部結合）は、3-2 で扱います。

## Q2-2-10 ★

```sql
SELECT order_id, count(*) AS 明細の行数, sum(quantity * unit_price) AS 合計金額
FROM order_items
GROUP BY order_id
ORDER BY order_id
LIMIT 10;
```

実行結果:

```
 order_id | 明細の行数 | 合計金額 
----------+------------+----------
        1 |          2 |    25400
        2 |          3 |     9140
        3 |          1 |    22800
        4 |          2 |     1760
        5 |          3 |    23600
        6 |          4 |    13060
        7 |          2 |     5780
        8 |          3 |    30400
        9 |          3 |    25880
       10 |          3 |    14440
(10 rows)
```

- 60 行出ます。上の結果は、`LIMIT 10` を付けて先頭の 10 行だけを表示しています。

## Q2-2-11 ★

```sql
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING count(*) >= 30;
```

実行結果:

```
   store    | 件数 
------------+------
 オンライン |   38
 梅田店     |   31
 渋谷店     |   35
(3 rows)
```

- 集約関数の結果で絞り込むので、WHERE ではなく HAVING を使います。

## Q2-2-12 ★

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING count(*) >= 3
ORDER BY count(*) DESC, customer_id;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
          17 |        8
           1 |        6
          12 |        6
           2 |        5
           8 |        5
           4 |        4
           6 |        4
          10 |        4
           3 |        3
           7 |        3
(10 rows)
```

- 注文が 1 回もない顧客（18〜20）は、orders に行がないので、グループも作られません。

## Q2-2-13 ★★

```sql
SELECT store, category, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store, category
ORDER BY store, category;
```

実行結果:

```
   store    | category | 件数 | 売上金額 
------------+----------+------+----------
 オンライン | 書籍     |    6 |    16350
 オンライン | 雑貨     |    9 |    16140
 オンライン | 食品     |    7 |     3740
 オンライン | 飲料     |   16 |     7144
 博多店     | 雑貨     |    3 |     8920
 博多店     | 食品     |    9 |     5140
 博多店     | 飲料     |    4 |      890
 梅田店     | 書籍     |    6 |    20230
 梅田店     | 雑貨     |    4 |     3240
 梅田店     | 食品     |   10 |     9740
 梅田店     | 飲料     |   11 |     4184
 渋谷店     | 書籍     |    2 |     4350
 渋谷店     | 雑貨     |    8 |    15120
 渋谷店     | 食品     |   17 |    14460
 渋谷店     | 飲料     |    8 |     2748
(15 rows)
```

- 15 行です。博多店には書籍の売上がないので、「博多店・書籍」のグループが作られません。
- GROUP BY が作るのは、データが存在する組み合わせのグループだけです。

## Q2-2-14 ★★

```sql
SELECT date_trunc('month', sold_on) AS 月, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY date_trunc('month', sold_on)
ORDER BY date_trunc('month', sold_on);
```

実行結果:

```
           月           | 件数 | 売上金額 
------------------------+------+----------
 2026-04-01 00:00:00+09 |   35 |    34834
 2026-05-01 00:00:00+09 |   41 |    40586
 2026-06-01 00:00:00+09 |   44 |    56976
(3 rows)
```

```sql
SELECT to_char(sold_on, 'YYYY-MM') AS 月, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY to_char(sold_on, 'YYYY-MM')
ORDER BY to_char(sold_on, 'YYYY-MM');
```

実行結果:

```
   月    | 件数 | 売上金額 
---------+------+----------
 2026-04 |   35 |    34834
 2026-05 |   41 |    40586
 2026-06 |   44 |    56976
(3 rows)
```

- sold_on は date ですが、結果は `2026-04-01 00:00:00+09` のように、タイムゾーン付きの日時で表示されています。
  - `pg_typeof` で確かめると、結果の型は `timestamp with time zone`（timestamptz）でした（下の実行結果）。
  - 公式ドキュメント「Date/Time Functions and Operators」の date_trunc の説明には、「date 型の値は、自動的に timestamp に変換される」とあります。実際の型（timestamptz）とは食い違っていて、timestamptz になる理由は確認できていません【未確認】。
  - 日付として表示したい場合は、`date_trunc('month', sold_on)::date` のように date に変換します。

```sql
SELECT pg_typeof(date_trunc('month', sold_on)) AS 型
FROM sales
LIMIT 1;
```

実行結果:

```
            型            
--------------------------
 timestamp with time zone
(1 row)
```

- 別解は、`to_char` で「年-月」の文字列にしてからグループ化しています。文字列の `'YYYY-MM'` は、並べ替えても月の順になります。
- 典型的な誤答: `GROUP BY EXTRACT(month FROM sold_on)`。月の数字だけでグループ化すると、年が違っても同じ月がまとめられてしまいます。今の sales は 3 か月分なので結果は変わりませんが、年をまたぐデータでは誤りになります。

## Q2-2-15 ★★

```sql
SELECT date_trunc('month', ordered_at) AS 月, count(*) AS 注文件数
FROM orders
GROUP BY date_trunc('month', ordered_at)
ORDER BY date_trunc('month', ordered_at);
```

実行結果:

```
           月           | 注文件数 
------------------------+----------
 2025-01-01 00:00:00+09 |        3
 2025-02-01 00:00:00+09 |        3
 2025-03-01 00:00:00+09 |        3
 2025-04-01 00:00:00+09 |        3
 2025-05-01 00:00:00+09 |        3
 2025-06-01 00:00:00+09 |        3
 2025-07-01 00:00:00+09 |        3
 2025-09-01 00:00:00+09 |        3
 2025-10-01 00:00:00+09 |        4
 2025-11-01 00:00:00+09 |        3
 2025-12-01 00:00:00+09 |        4
 2026-01-01 00:00:00+09 |        3
 2026-02-01 00:00:00+09 |        4
 2026-03-01 00:00:00+09 |        3
 2026-04-01 00:00:00+09 |        4
 2026-05-01 00:00:00+09 |        5
 2026-06-01 00:00:00+09 |        6
(17 rows)
```

- 2025 年 8 月には注文がありません。GROUP BY は、存在する行からグループを作るので、行のない月のグループは作られません。
- 件数 0 の月も出すには、月の一覧を別に作って外部結合する必要があります（3-2 以降と、Phase 7 で扱う generate_series の組み合わせ）。

## Q2-2-16 ★★

```sql
SELECT staff, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
WHERE staff IS NOT NULL
GROUP BY staff
ORDER BY sum(quantity * unit_price) DESC;
```

実行結果:

```
 staff | 件数 | 売上金額 
-------+------+----------
 菊地  |   16 |    23624
 工藤  |   16 |    14950
 石川  |   10 |    14280
 上田  |   15 |    13848
 岡本  |   15 |    13770
 青木  |   10 |     8550
(6 rows)
```

- WHERE を付けないと、staff が NULL の行（オンライン）が 1 つのグループになって出てきます。
- `WHERE staff <> NULL` と書くと、条件が常に NULL になり、1 行も残りません（1-3）。

## Q2-2-17 ★★

```sql
SELECT referrer_id, count(*) AS 紹介した人数
FROM customers
WHERE referrer_id IS NOT NULL
GROUP BY referrer_id
ORDER BY referrer_id;
```

実行結果:

```
 referrer_id | 紹介した人数 
-------------+--------------
           1 |            2
           2 |            1
           3 |            1
           6 |            1
          10 |            1
(5 rows)
```

除かなかった場合:

```sql
SELECT referrer_id, count(*) AS 紹介した人数
FROM customers
GROUP BY referrer_id
ORDER BY referrer_id;
```

実行結果:

```
 referrer_id | 紹介した人数 
-------------+--------------
           1 |            2
           2 |            1
           3 |            1
           6 |            1
          10 |            1
      (null) |           14
(6 rows)
```

- referrer_id が NULL の 14 人（紹介者のいない顧客）が、1 つのグループにまとまって出ます。これは「NULL という紹介者が 14 人紹介した」という意味ではありません。
- NULL の並び順は、昇順では最後です（1-4）。

## Q2-2-18 ★★

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
WHERE category IN ('食品', '飲料')
GROUP BY store
HAVING sum(quantity * unit_price) >= 10000;
```

実行結果:

```
   store    | 売上金額 
------------+----------
 オンライン |    10884
 梅田店     |    13924
 渋谷店     |    17208
(3 rows)
```

- 分類の条件は、集約の前に行を絞るので WHERE に書きます。
- 合計金額の条件は、集約した後にグループを絞るので HAVING に書きます。
- 博多店は、食品と飲料の合計が 10,000 円に届かないので出ません。

## Q2-2-19 ★★

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
WHERE status <> 'cancelled'
GROUP BY customer_id
HAVING count(*) >= 4
ORDER BY customer_id;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
           1 |        5
           2 |        5
           4 |        4
           6 |        4
           8 |        4
          12 |        5
          17 |        7
(7 rows)
```

```sql
SELECT customer_id, count(*) FILTER (WHERE status <> 'cancelled') AS 注文回数
FROM orders
GROUP BY customer_id
HAVING count(*) FILTER (WHERE status <> 'cancelled') >= 4
ORDER BY customer_id;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
           1 |        5
           2 |        5
           4 |        4
           6 |        4
           8 |        4
          12 |        5
          17 |        7
(7 rows)
```

- Q2-2-12 の結果で注文回数が 4 回以上の顧客（8 人）と比べると、顧客 10 が消えています。顧客 10 は注文 4 回のうち 1 回がキャンセルなので、WHERE でキャンセルを除くと 3 回になり、HAVING の条件に合わなくなります。
- 顧客 1・8・12・17 も回数が 1 回ずつ減っていますが、4 回以上なので残っています。
- 別解は、FILTER で数える行を絞っています。全体の注文回数も同じ行に並べたい場合は、別解の書き方が便利です。

## Q2-2-20 ★★

```sql
SELECT order_id, sum(quantity * unit_price) AS 合計金額
FROM order_items
GROUP BY order_id
HAVING sum(quantity * unit_price) >= 30000
ORDER BY sum(quantity * unit_price) DESC;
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

## Q2-2-21 ★★

```sql
SELECT product_id, sum(quantity) AS 販売数量
FROM order_items
GROUP BY product_id
ORDER BY sum(quantity) DESC
LIMIT 5;
```

実行結果:

```
 product_id | 販売数量 
------------+----------
         24 |       31
         25 |       23
         23 |       21
          5 |       12
         27 |       11
(5 rows)
```

5 位の数量（11）に並ぶ商品を確かめます。

```sql
SELECT product_id, sum(quantity) AS 販売数量
FROM order_items
GROUP BY product_id
HAVING sum(quantity) = 11;
```

実行結果:

```
 product_id | 販売数量 
------------+----------
         27 |       11
         10 |       11
(2 rows)
```

- 商品 10 と 27 が、どちらも 11 個です。`ORDER BY sum(quantity) DESC` だけでは、どちらが 5 位に入るかが決まりません（1-4）。
- 2 つ目の並べ替えのキーを加えて、順序を決めます。

```sql
SELECT product_id, sum(quantity) AS 販売数量
FROM order_items
GROUP BY product_id
ORDER BY sum(quantity) DESC, product_id
LIMIT 5;
```

実行結果:

```
 product_id | 販売数量 
------------+----------
         24 |       31
         25 |       23
         23 |       21
          5 |       12
         10 |       11
(5 rows)
```

- これで、同じ数量なら商品 id の小さい方が先になり、結果が毎回同じになります。ただし、商品 27 は 5 位と同じ数量なのに表示されないことに変わりはありません。同順位をすべて出す方法は、Phase 7 のウィンドウ関数で扱います。

## Q2-2-22 ★★

```sql
SELECT store, payment, count(*) AS 件数
FROM sales
GROUP BY store;
```

実行結果:

```
ERROR:  column "sales.payment" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT store, payment, count(*) AS 件数
                      ^
```

- payment は GROUP BY に書かれておらず、集約関数の中でもありません。1 つの店舗のグループには、複数の payment の値があるので、どれを出すかが決まりません。
- 直し方: 支払い方法ごとに分けたいなら `GROUP BY store, payment` にします。

```sql
SELECT store, payment, count(*) AS 件数
FROM sales
GROUP BY store, payment
ORDER BY store, payment;
```

実行結果:

```
   store    | payment | 件数 
------------+---------+------
 オンライン | card    |   32
 オンライン | cash    |    5
 オンライン | qr      |    1
 博多店     | card    |    4
 博多店     | cash    |    7
 博多店     | qr      |    5
 梅田店     | card    |   17
 梅田店     | cash    |    7
 梅田店     | qr      |    7
 渋谷店     | card    |   11
 渋谷店     | cash    |   14
 渋谷店     | qr      |   10
(12 rows)
```

```sql
SELECT store, count(*) AS 件数
FROM sales
WHERE count(*) >= 30
GROUP BY store;
```

実行結果:

```
ERROR:  aggregate functions are not allowed in WHERE
LINE 3: WHERE count(*) >= 30
              ^
```

- WHERE は、グループを作る前に行を絞ります。その時点では、まだ count(*) が計算されていないので、WHERE には集約関数を書けません（公式ドキュメント「Aggregate Expressions」）。
- 直し方: 集約した結果の条件は、HAVING に書きます（Q2-2-11）。

## Q2-2-23 ★★

```sql
SELECT prefecture, string_agg(name, '、' ORDER BY id) AS 顧客
FROM customers
GROUP BY prefecture;
```

実行結果:

```
 prefecture |                               顧客                               
------------+------------------------------------------------------------------
 京都府     | 井上 陽菜
 北海道     | 小林 大輔
 大阪府     | 佐藤 健、中村 由美、加藤 愛、林 結衣
 愛知県     | 田中 一郎、松本 蓮
 東京都     | 山田 太郎、鈴木 花子、伊藤 さくら、山本 真理、佐藤 健、清水 悠斗
 沖縄県     | 池田 誠
 神奈川県   | 高橋 美咲、吉田 拓海、森 美月
 福岡県     | 渡辺 翔、木村 修
(8 rows)
```

- `ORDER BY id` は、string_agg の引数の中に書きます。つなぐ順序を指定しないと、順序は決まりません（公式ドキュメント「Aggregate Functions」）。
- 引数の中の ORDER BY は、つなぐ順序だけを決めます。結果の行の並び順は、文の最後の ORDER BY で決めます。

## Q2-2-24 ★★

```sql
SELECT CASE EXTRACT(isodow FROM sold_on)
           WHEN 1 THEN '月' WHEN 2 THEN '火' WHEN 3 THEN '水' WHEN 4 THEN '木'
           WHEN 5 THEN '金' WHEN 6 THEN '土' WHEN 7 THEN '日'
       END AS 曜日,
       count(*) AS 件数
FROM sales
GROUP BY EXTRACT(isodow FROM sold_on)
ORDER BY EXTRACT(isodow FROM sold_on);
```

実行結果:

```
 曜日 | 件数 
------+------
 月   |   17
 火   |   19
 水   |   17
 木   |   15
 金   |   13
 土   |   18
 日   |   21
(7 rows)
```

- `isodow` は、月曜を 1、日曜を 7 とする曜日の番号です（公式ドキュメント「Date/Time Functions and Operators」）。1-6 で使った `dow` は日曜が 0 なので、月曜から並べるには `isodow` の方が扱いやすくなります。
- GROUP BY は `EXTRACT(isodow FROM sold_on)` です。SELECT の CASE は、GROUP BY の式を使った式なので、SELECT に書けます。

```sql
SELECT to_char(sold_on, 'ID') AS 番号, count(*) AS 件数
FROM sales
GROUP BY to_char(sold_on, 'ID')
ORDER BY to_char(sold_on, 'ID');
```

実行結果:

```
 番号 | 件数 
------+------
 1    |   17
 2    |   19
 3    |   17
 4    |   15
 5    |   13
 6    |   18
 7    |   21
(7 rows)
```

- 別解は、`to_char` の `ID`（ISO 8601 の曜日。月曜が 1、日曜が 7。公式ドキュメント「Data Type Formatting Functions」）でグループ化しています。曜日の名前にするには、解答と同じように CASE が必要です。

## Q2-2-25 ★★★

```sql
SELECT store,
       count(*) AS 件数,
       sum(quantity * unit_price) AS 売上金額,
       sum(quantity * unit_price - COALESCE(discount, 0)) AS 値引き後の売上金額,
       count(*) FILTER (WHERE discount > 0) AS 値引きあり,
       round(avg(quantity * unit_price)) AS 平均売上金額
FROM sales
GROUP BY store
ORDER BY store;
```

実行結果:

```
   store    | 件数 | 売上金額 | 値引き後の売上金額 | 値引きあり | 平均売上金額 
------------+------+----------+--------------------+------------+--------------
 オンライン |   38 |    43374 |              42574 |          4 |         1141
 博多店     |   16 |    14950 |              14150 |          5 |          934
 梅田店     |   31 |    37394 |              35094 |         14 |         1206
 渋谷店     |   35 |    36678 |              35228 |          8 |         1048
(4 rows)
```

- 2-1 で使った集約関数・COALESCE・FILTER は、GROUP BY と組み合わせても同じように使えます。すべて、グループごとに計算されます。
- 値引き後の金額で COALESCE を忘れると、discount が NULL の行の金額が抜け落ちます（2-1 の Q2-1-20）。

## Q2-2-26 ★★★

```sql
SELECT store,
       count(*) FILTER (WHERE payment = 'cash') AS cash,
       count(*) FILTER (WHERE payment = 'card') AS card,
       count(*) FILTER (WHERE payment = 'qr') AS qr
FROM sales
GROUP BY store
ORDER BY store;
```

実行結果:

```
   store    | cash | card | qr 
------------+------+------+----
 オンライン |    5 |   32 |  1
 博多店     |    7 |    4 |  5
 梅田店     |    7 |   17 |  7
 渋谷店     |   14 |   11 | 10
(4 rows)
```

- GROUP BY で店舗ごとに 1 行にし、FILTER で支払い方法ごとの件数を列にしています。
- Q2-2-22 の直した SQL 1（`GROUP BY store, payment`）と同じ数字を、縦ではなく横に並べた形です。

## Q2-2-27 ★★★

```sql
SELECT to_char(sold_on, 'YYYY-MM') AS 月,
       sum(quantity * unit_price) FILTER (WHERE store = '渋谷店') AS 渋谷店,
       sum(quantity * unit_price) FILTER (WHERE store = '梅田店') AS 梅田店,
       sum(quantity * unit_price) FILTER (WHERE store = '博多店') AS 博多店,
       sum(quantity * unit_price) FILTER (WHERE store = 'オンライン') AS オンライン
FROM sales
GROUP BY to_char(sold_on, 'YYYY-MM')
ORDER BY to_char(sold_on, 'YYYY-MM');
```

実行結果:

```
   月    | 渋谷店 | 梅田店 | 博多店 | オンライン 
---------+--------+--------+--------+------------
 2026-04 |   9510 |   7350 |   7120 |      10854
 2026-05 |  12680 |  18166 |   1260 |       8480
 2026-06 |  14488 |  11878 |   6570 |      24040
(3 rows)
```

- ある月に売上のない店舗があると、その列は 0 ではなく NULL になります（2-1 の 5 節）。0 と表示したい場合は、`COALESCE(sum(...) FILTER (...), 0)` と書きます。

## Q2-2-28 ★★★

```sql
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING store <> 'オンライン';
```

実行結果:

```
 store  | 件数 
--------+------
 博多店 |   16
 梅田店 |   31
 渋谷店 |   35
(3 rows)
```

```sql
SELECT store, count(*) AS 件数
FROM sales
WHERE store <> 'オンライン'
GROUP BY store;
```

実行結果:

```
 store  | 件数 
--------+------
 博多店 |   16
 梅田店 |   31
 渋谷店 |   35
(3 rows)
```

- WHERE に書く方がよい書き方です。
- store はグループ化した列なので、HAVING にも書けます。結果も同じです。
- ただし、HAVING に書くと、オンラインの 38 行もいったんグループ化し、件数を数えてから捨てることになります。WHERE に書けば、その 38 行はグループ化の前に除かれます。公式ドキュメントのチュートリアル「Aggregate Functions」でも、集約関数を必要としない条件は WHERE に書く方が効率的だと説明されています。
- 読む人にとっても、「行の条件は WHERE、集約した結果の条件は HAVING」と分かれている方が、意図が読み取りやすくなります。
