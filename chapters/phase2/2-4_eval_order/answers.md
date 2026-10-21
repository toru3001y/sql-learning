# 2-4 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q2-4-01 ★

FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT

- 書く順序では SELECT が先頭ですが、処理は FROM・WHERE・GROUP BY・HAVING の後です（公式ドキュメント「SELECT」の説明）。
- SELECT DISTINCT を使う場合、DISTINCT は SELECT と ORDER BY の間です。

## Q2-4-02 ★

```sql
SELECT item, quantity * unit_price AS 金額
FROM sales
WHERE 金額 >= 10000;
```

実行結果:

```
ERROR:  column "金額" does not exist
LINE 3: WHERE 金額 >= 10000;
              ^
HINT:  Perhaps you meant to reference the column "sales.id".
```

- WHERE は、SELECT より前に処理されます。WHERE の時点では、SELECT の別名 `金額` はまだありません。そのため「列 "金額" は存在しない」というエラーになります。
- 直し方: WHERE には、別名ではなく式をそのまま書きます。

```sql
SELECT item, quantity * unit_price AS 金額
FROM sales
WHERE quantity * unit_price >= 10000;
```

実行結果:

```
 item | 金額 
------+------
(0 rows)
```

## Q2-4-03 ★

```sql
SELECT item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 DESC
LIMIT 5;
```

実行結果:

```
        item        | 金額 
--------------------+------
 技術書             | 7600
 技術書             | 7600
 モバイルバッテリー | 5960
 イヤホン           | 3960
 文庫本             | 3900
(5 rows)
```

- ORDER BY は SELECT の後に処理されるので、別名を使えます。
- 5 位と 6 位の金額が同じ場合、どちらが出るかは決まりません（1-4）。結果が毎回同じであってほしいなら、`ORDER BY 金額 DESC, id` のように並べ替えのキーを加えます。

## Q2-4-04 ★

```sql
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING 件数 >= 30;
```

実行結果:

```
ERROR:  column "件数" does not exist
LINE 4: HAVING 件数 >= 30;
               ^
HINT:  Perhaps you meant to reference the column "sales.id".
```

- HAVING も、SELECT より前に処理されます。HAVING の時点では、別名 `件数` はまだありません（公式ドキュメント「SELECT」の SELECT リストの説明で、別名は WHERE と HAVING では使えないとされています）。
- 直し方: HAVING には、集約関数をそのまま書きます。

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

## Q2-4-05 ★

```sql
SELECT to_char(sold_on, 'YYYY-MM') AS 月, count(*) AS 件数
FROM sales
GROUP BY 月
ORDER BY 月;
```

実行結果:

```
   月    | 件数 
---------+------
 2026-04 |   35
 2026-05 |   41
 2026-06 |   44
(3 rows)
```

- GROUP BY で別名を使えるのは、PostgreSQL の拡張です（公式ドキュメント「SELECT」の Compatibility）。処理の順序では GROUP BY は SELECT より前ですが、PostgreSQL が特別に認めています。
- SQL-92 の標準では、GROUP BY に書けるのは入力の列の名前に基づく式だけで、出力の列の名前（別名）は書けません（同じ Compatibility）。標準に沿った書き方にしたい場合は、GROUP BY に式をそのまま書きます。

## Q2-4-06 ★

- `GROUP BY 1`: SELECT の 1 番目の列（category）でグループ化する
- `ORDER BY 2 DESC`: SELECT の 2 番目の列（数量）の降順に並べる

```sql
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY category
ORDER BY 数量 DESC;
```

実行結果:

```
 category | 数量 
----------+------
 飲料     |   94
 食品     |   91
 雑貨     |   33
 書籍     |   27
(4 rows)
```

```sql
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY 1
ORDER BY 2 DESC;
```

実行結果:

```
 category | 数量 
----------+------
 飲料     |   94
 食品     |   91
 雑貨     |   33
 書籍     |   27
(4 rows)
```

- 結果は同じです。
- 列の番号は、SELECT の列の順序を入れ替えると、何でグループ化するか・何で並べるかが変わってしまいます。

## Q2-4-07 ★★

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY 売上金額 / 1000;
```

実行結果:

```
ERROR:  column "売上金額" does not exist
LINE 4: ORDER BY 売上金額 / 1000;
                 ^
```

- ORDER BY で別名を使えるのは、別名を単独で書いたときだけです。`売上金額 / 1000` のように式の中で使うと、別名とは解釈されず、テーブルの列 `売上金額` を探してエラーになります（公式ドキュメント「Queries」の ORDER BY の節）。
- 直し方: 別名をそのまま書くか、式の中では元の式を使います。

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY 売上金額;
```

実行結果:

```
   store    | 売上金額 
------------+----------
 博多店     |    14950
 渋谷店     |    36678
 梅田店     |    37394
 オンライン |    43374
(4 rows)
```

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY sum(quantity * unit_price) / 1000;
```

実行結果:

```
   store    | 売上金額 
------------+----------
 博多店     |    14950
 渋谷店     |    36678
 梅田店     |    37394
 オンライン |    43374
(4 rows)
```

- 1,000 で割っても順序は変わらないので、この例では別名をそのまま書けば十分です。

## Q2-4-08 ★★

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
WHERE count(*) >= 5
GROUP BY customer_id;
```

実行結果:

```
ERROR:  aggregate functions are not allowed in WHERE
LINE 3: WHERE count(*) >= 5
              ^
```

- WHERE は、GROUP BY（集約）より前に処理されます。WHERE の時点では、どの行を集約するかがまだ決まっていないので、集約関数の結果もありません（公式ドキュメント「Aggregate Expressions」）。
- 直し方: 集約した結果の条件は、HAVING に書きます。

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING count(*) >= 5;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
          17 |        8
           1 |        6
           2 |        5
          12 |        6
           8 |        5
(5 rows)
```

## Q2-4-09 ★★

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING status <> 'cancelled';
```

実行結果:

```
ERROR:  column "orders.status" must appear in the GROUP BY clause or be used in an aggregate function
LINE 4: HAVING status <> 'cancelled';
               ^
```

- HAVING は、GROUP BY の後に、**グループ**を絞ります。1 人の顧客のグループには複数の注文があり、status の値も複数あり得ます。グループに対して 1 つに決まらない status は、HAVING では参照できません（公式ドキュメント「SELECT」の HAVING 句の説明）。
- 「キャンセル以外の注文だけを数える」のは、グループを作る前に行を絞ることなので、WHERE に書きます。

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
WHERE status <> 'cancelled'
GROUP BY customer_id;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
           4 |        4
          14 |        1
           3 |        3
          17 |        7
           9 |        1
          13 |        2
           7 |        3
          10 |        3
           1 |        5
           5 |        2
           2 |        5
          15 |        2
           6 |        4
          12 |        5
          11 |        2
           8 |        4
(16 rows)
```

## Q2-4-10 ★★

- 処理の順序では、ORDER BY（7）が LIMIT（8）より先です。すべての行を金額の順に並べ終わってから、先頭の 3 行を返します。
- そのため、「どの 3 行を取るか」は、並べ替えの結果で決まります。

```sql
SELECT id, item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 DESC, id
LIMIT 3;
```

実行結果:

```
 id |        item        | 金額 
----+--------------------+------
 28 | 技術書             | 7600
 69 | 技術書             | 7600
 94 | モバイルバッテリー | 5960
(3 rows)
```

4〜6 位は、先頭の 3 行を飛ばしてから 3 行を返します。

```sql
SELECT id, item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 DESC, id
LIMIT 3 OFFSET 3;
```

実行結果:

```
 id |   item   | 金額 
----+----------+------
 17 | イヤホン | 3960
 99 | 文庫本   | 3900
 15 | 技術書   | 3800
(3 rows)
```

- `OFFSET 3` も、ORDER BY の後に処理されます（1-4）。
- `id` を並べ替えのキーに加えているので、同じ金額の行があっても順序が決まり、1〜3 位と 4〜6 位の間で行が重複したり抜けたりしません。

## Q2-4-11 ★★

- 処理の順序では、DISTINCT（6）が ORDER BY（7）より先です。
- DISTINCT で都道府県ごとに 1 行にまとめた後では、1 行の東京都に対して registered_at の値が 6 つあり、どれで並べるかが決まりません。
- そのため、SELECT DISTINCT では、ORDER BY に SELECT にない列を書くとエラーになります（2-3 の Q2-3-13 のエラーメッセージ「for SELECT DISTINCT, ORDER BY expressions must appear in select list」）。
- DISTINCT を使わない SELECT では、ORDER BY に SELECT にない列を書けます（公式ドキュメント「SELECT」の ORDER BY 句の説明）。行がまとめられていないので、各行の値が 1 つに決まるからです。

## Q2-4-12 ★★★

```sql
SELECT date_trunc('month', ordered_at) AS ordered_at, count(*) AS 件数
FROM orders
GROUP BY ordered_at
ORDER BY ordered_at;
```

実行結果:

```
       ordered_at       | 件数 
------------------------+------
 2025-01-01 00:00:00+09 |    1
 2025-01-01 00:00:00+09 |    1
 2025-01-01 00:00:00+09 |    1
 2025-02-01 00:00:00+09 |    1
 2025-02-01 00:00:00+09 |    1
 2025-02-01 00:00:00+09 |    1
 2025-03-01 00:00:00+09 |    1
 2025-03-01 00:00:00+09 |    1
 2025-03-01 00:00:00+09 |    1
 2025-04-01 00:00:00+09 |    1
 2025-04-01 00:00:00+09 |    1
 2025-04-01 00:00:00+09 |    1
 2025-05-01 00:00:00+09 |    1
 2025-05-01 00:00:00+09 |    1
 2025-05-01 00:00:00+09 |    1
 2025-06-01 00:00:00+09 |    1
 2025-06-01 00:00:00+09 |    1
 2025-06-01 00:00:00+09 |    1
 2025-07-01 00:00:00+09 |    1
 2025-07-01 00:00:00+09 |    1
 2025-07-01 00:00:00+09 |    1
 2025-09-01 00:00:00+09 |    1
 2025-09-01 00:00:00+09 |    1
 2025-09-01 00:00:00+09 |    1
 2025-10-01 00:00:00+09 |    1
 2025-10-01 00:00:00+09 |    1
 2025-10-01 00:00:00+09 |    1
 2025-10-01 00:00:00+09 |    1
 2025-11-01 00:00:00+09 |    1
 2025-11-01 00:00:00+09 |    1
 2025-11-01 00:00:00+09 |    1
 2025-12-01 00:00:00+09 |    1
 2025-12-01 00:00:00+09 |    1
 2025-12-01 00:00:00+09 |    1
 2025-12-01 00:00:00+09 |    1
 2026-01-01 00:00:00+09 |    1
 2026-01-01 00:00:00+09 |    1
 2026-01-01 00:00:00+09 |    1
 2026-02-01 00:00:00+09 |    2
 2026-02-01 00:00:00+09 |    1
 2026-02-01 00:00:00+09 |    1
 2026-03-01 00:00:00+09 |    1
 2026-03-01 00:00:00+09 |    1
 2026-03-01 00:00:00+09 |    1
 2026-04-01 00:00:00+09 |    1
 2026-04-01 00:00:00+09 |    1
 2026-04-01 00:00:00+09 |    1
 2026-04-01 00:00:00+09 |    1
 2026-05-01 00:00:00+09 |    1
 2026-05-01 00:00:00+09 |    1
 2026-05-01 00:00:00+09 |    1
 2026-05-01 00:00:00+09 |    1
 2026-05-01 00:00:00+09 |    1
 2026-06-01 00:00:00+09 |    1
 2026-06-01 00:00:00+09 |    1
 2026-06-01 00:00:00+09 |    1
 2026-06-01 00:00:00+09 |    1
 2026-06-01 00:00:00+09 |    1
 2026-06-01 00:00:00+09 |    1
(59 rows)
```

- 同じ月の行が何行も出て、件数はほとんど 1 です。
- 別名 `ordered_at` が、テーブルの列 ordered_at と同じ名前です。GROUP BY では、名前があいまいなときは入力の列（テーブルの列）と解釈されます（公式ドキュメント「SELECT」の GROUP BY 句の説明）。
- そのため、月ではなく、注文日時そのもので（ほぼ 1 行ずつ）グループ化されています。2 件になっているのは、注文日時が同じ注文 39 と 40 です。
- 直し方: 別名を、テーブルの列名と違う名前にします。

```sql
SELECT date_trunc('month', ordered_at) AS 月, count(*) AS 件数
FROM orders
GROUP BY 月
ORDER BY 月;
```

実行結果:

```
           月           | 件数 
------------------------+------
 2025-01-01 00:00:00+09 |    3
 2025-02-01 00:00:00+09 |    3
 2025-03-01 00:00:00+09 |    3
 2025-04-01 00:00:00+09 |    3
 2025-05-01 00:00:00+09 |    3
 2025-06-01 00:00:00+09 |    3
 2025-07-01 00:00:00+09 |    3
 2025-09-01 00:00:00+09 |    3
 2025-10-01 00:00:00+09 |    4
 2025-11-01 00:00:00+09 |    3
 2025-12-01 00:00:00+09 |    4
 2026-01-01 00:00:00+09 |    3
 2026-02-01 00:00:00+09 |    4
 2026-03-01 00:00:00+09 |    3
 2026-04-01 00:00:00+09 |    4
 2026-05-01 00:00:00+09 |    5
 2026-06-01 00:00:00+09 |    6
(17 rows)
```

## Q2-4-13 ★★★

```sql
SELECT id, name AS price, price AS 価格
FROM products
ORDER BY price
LIMIT 5;
```

実行結果:

```
 id |             price              | 価格 
----+--------------------------------+------
 21 | Docker 入門 旧版               | 2600
 11 | HDMI ケーブル 2m               | 1480
 19 | Java 設計パターン              | 3800
 12 | Lightning - usb-c 変換ケーブル | 1980
 18 | PostgreSQL 徹底解説            | 4800
(5 rows)
```

- 商品名の順に並んでいます。
- 別名 `price`（中身は name）が、テーブルの列 price と同じ名前です。ORDER BY では、名前があいまいなときは出力の列（別名）と解釈されます。GROUP BY とは逆です（公式ドキュメント「SELECT」の ORDER BY 句の説明）。
- そのため、`ORDER BY price` は、別名 `price`（商品名）で並べています。
- Q2-4-12 と合わせると、同じ名前の別名は、GROUP BY と ORDER BY で別のものを指してしまいます。テーブルの列名と同じ別名は付けないようにします。

```sql
SELECT id, name AS 商品名, price AS 価格
FROM products
ORDER BY 価格
LIMIT 5;
```

実行結果:

```
 id |          商品名          | 価格 
----+--------------------------+------
 24 | 緑茶 500ml               |  150
 23 | 果汁100%オレンジジュース |  180
 27 | エナジードリンク 250ml   |  220
 25 | ドリップコーヒー 10袋    |  980
  8 | 有線マウス W0            | 1000
(5 rows)
```

## Q2-4-14 ★★★

| 句 | 残る数 | 確かめ方 |
|---|---|---|
| FROM | 120 行 | `SELECT count(*) FROM sales` |
| WHERE | 82 行 | WHERE を付けて count(*) |
| GROUP BY | 55 グループ | WHERE を付けて `count(DISTINCT sold_on)`（グループの数は、sold_on の種類の数） |
| HAVING | 20 グループ | LIMIT を外して実行し、行数を見る |
| LIMIT | 5 行 | 元の SQL を実行する |

```sql
SELECT count(*) AS "FROMの後",
       count(*) FILTER (WHERE store <> 'オンライン') AS "WHEREの後",
       count(DISTINCT sold_on) FILTER (WHERE store <> 'オンライン') AS "GROUP BYの後"
FROM sales;
```

実行結果:

```
 FROMの後 | WHEREの後 | GROUP BYの後 
----------+-----------+--------------
      120 |        82 |           55
(1 row)
```

```sql
SELECT sold_on, count(*) AS 件数
FROM sales
WHERE store <> 'オンライン'
GROUP BY sold_on
HAVING count(*) >= 2
ORDER BY 件数 DESC, sold_on;
```

実行結果:

```
  sold_on   | 件数 
------------+------
 2026-06-17 |    5
 2026-04-18 |    3
 2026-04-27 |    3
 2026-05-10 |    3
 2026-06-09 |    3
 2026-04-01 |    2
 2026-04-07 |    2
 2026-04-13 |    2
 2026-05-03 |    2
 2026-05-08 |    2
 2026-05-14 |    2
 2026-05-16 |    2
 2026-05-21 |    2
 2026-05-25 |    2
 2026-05-26 |    2
 2026-05-31 |    2
 2026-06-08 |    2
 2026-06-15 |    2
 2026-06-25 |    2
 2026-06-30 |    2
(20 rows)
```

```sql
SELECT sold_on, count(*) AS 件数
FROM sales
WHERE store <> 'オンライン'
GROUP BY sold_on
HAVING count(*) >= 2
ORDER BY 件数 DESC, sold_on
LIMIT 5;
```

実行結果:

```
  sold_on   | 件数 
------------+------
 2026-06-17 |    5
 2026-04-18 |    3
 2026-04-27 |    3
 2026-05-10 |    3
 2026-06-09 |    3
(5 rows)
```

- 1 つ目の SQL では、WHERE の条件を FILTER で書いて、FROM の後・WHERE の後・GROUP BY の後の数を 1 行で出しています。
- GROUP BY の後のグループの数は、WHERE で残った行の sold_on の種類の数と同じです。
- ORDER BY は、並び順を変えるだけで、行の数は変えません。
