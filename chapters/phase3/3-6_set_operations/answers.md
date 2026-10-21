# 3-6 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q3-6-01 ★

```sql
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
UNION
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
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

- 最後の ORDER BY は、UNION の結果全体を並べます（README の 4 節）。

## Q3-6-02 ★

```sql
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
INTERSECT
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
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
           8
          10
          12
          17
(10 rows)
```

## Q3-6-03 ★

```sql
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
EXCEPT
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
ORDER BY customer_id;
```

実行結果:

```
 customer_id 
-------------
           7
           9
          11
          13
          14
          15
(6 rows)
```

- 「2026 年にあって、2025 年前半にない」なので、2026 年の問い合わせを先に書きます。README の 2 節の EXCEPT とは、順序が逆です。

## Q3-6-04 ★

```sql
SELECT count(*) AS 行数
FROM (SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
      UNION
      SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01') AS t;
```

実行結果:

```
 行数 
------
   17
(1 row)
```

```sql
SELECT count(*) AS 行数
FROM (SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
      UNION ALL
      SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01') AS t;
```

実行結果:

```
 行数 
------
   43
(1 row)
```

- UNION は重複を除くので、顧客の人数になります。UNION ALL は除かないので、2 つの期間の注文の件数の合計になります。
- 同じ顧客が同じ期間に複数回注文していると、その顧客は UNION ALL では何度も出てきます。

## Q3-6-05 ★

```sql
SELECT prefecture FROM stores
UNION
SELECT prefecture FROM customers
ORDER BY prefecture;
```

実行結果:

```
 prefecture 
------------
 京都府
 北海道
 大阪府
 愛知県
 東京都
 沖縄県
 神奈川県
 福岡県
(8 rows)
```

## Q3-6-06 ★

```sql
SELECT name FROM stores
UNION
SELECT store FROM sales;
```

実行結果:

```
    name    
------------
 渋谷店
 オンライン
 梅田店
 博多店
 新宿店
(5 rows)
```

- 列名が違っても（name と store）、列の数と型（text）が同じなら UNION できます。結果の列名は、最初の問い合わせの name です。
- 新宿店（stores だけ）とオンライン（sales だけ）の両方が入り、5 行です。

## Q3-6-07 ★

```sql
SELECT *
FROM (VALUES ('cash', '現金'), ('card', 'カード'), ('qr', 'QR決済')) AS t (code, label);
```

実行結果:

```
 code | label  
------+--------
 cash | 現金
 card | カード
 qr   | QR決済
(3 rows)
```

```sql
VALUES ('cash', '現金'), ('card', 'カード'), ('qr', 'QR決済');
```

実行結果:

```
 column1 | column2 
---------+---------
 cash    | 現金
 card    | カード
 qr      | QR決済
(3 rows)
```

- 別解のように VALUES だけでも実行できますが、列名が column1・column2 になります（公式ドキュメント「Queries」の VALUES Lists）。

## Q3-6-08 ★

```sql
SELECT id, name FROM customers
UNION
SELECT id FROM products;
```

実行結果:

```
ERROR:  each UNION query must have the same number of columns
LINE 3: SELECT id FROM products;
               ^
```

- 1 つ目は 2 列、2 つ目は 1 列です。集合演算の 2 つの問い合わせは、同じ数の列を返す必要があります（公式ドキュメント「Queries」の Combining Queries）。

## Q3-6-09 ★★

```sql
SELECT id FROM customers
UNION
SELECT name FROM products;
```

実行結果:

```
ERROR:  UNION types bigint and text cannot be matched
LINE 3: SELECT name FROM products;
               ^
```

- bigint と text は、1 つの型にそろえられないのでエラーになります（公式ドキュメント「UNION, CASE, and Related Constructs」）。
- UNION するには、型をそろえます。id を文字列にすれば、UNION できます。ただし、id と商品名を 1 つの列に混ぜることに意味があるかは、別に考える必要があります。

```sql
SELECT id::text AS 値 FROM customers WHERE id <= 2
UNION ALL
SELECT name FROM products WHERE id <= 2;
```

実行結果:

```
           値            
-------------------------
 1
 2
 メカニカルキーボード K1
 静音キーボード S2
(4 rows)
```

## Q3-6-10 ★★

```sql
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01' ORDER BY customer_id
UNION
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01';
```

実行結果:

```
ERROR:  syntax error at or near "UNION"
LINE 2: UNION
        ^
```

- 集合演算の途中の問い合わせに、括弧なしで ORDER BY を書くと、構文エラーになります（公式ドキュメント「Queries」の Combining Queries）。
- 直し方: 並べ替えたいのは結果全体なので、ORDER BY を最後に書きます（Q3-6-01）。

## Q3-6-11 ★★

```sql
SELECT id AS 顧客id, name AS 名前 FROM customers WHERE id <= 2
UNION ALL
SELECT id, name FROM products WHERE id <= 2;
```

実行結果:

```
 顧客id |          名前           
--------+-------------------------
      1 | 山田 太郎
      2 | 鈴木 花子
      1 | メカニカルキーボード K1
      2 | 静音キーボード S2
(4 rows)
```

- 結果の列名は、最初の問い合わせで付けた「顧客id」「名前」です。2 つ目の問い合わせの列名は使われません。
- 商品の行も「顧客id」の列に入っています。集合演算は、列の名前ではなく位置で対応させます。

## Q3-6-12 ★★

```sql
SELECT id FROM products
EXCEPT
SELECT product_id FROM order_items
ORDER BY id;
```

実行結果:

```
 id 
----
 15
 22
 29
 30
(4 rows)
```

- 3-5 の Q3-5-03 と同じ商品 id（15、22、29、30）です。
- EXCEPT は、結果に出せる列が、両方の問い合わせにある列だけです。商品名も出したいときは、NOT EXISTS の方が書きやすくなります（EXCEPT で書くなら、この結果を IN のサブクエリにして products から取り出します）。

## Q3-6-13 ★★

```sql
(SELECT name AS 店舗名, '店舗マスタだけ' AS ある場所 FROM stores
 EXCEPT
 SELECT store, '店舗マスタだけ' FROM sales)
UNION ALL
(SELECT store, '売上だけ' FROM sales
 EXCEPT
 SELECT name, '売上だけ' FROM stores);
```

実行結果:

```
   店舗名   |    ある場所    
------------+----------------
 新宿店     | 店舗マスタだけ
 オンライン | 売上だけ
(2 rows)
```

- 1 つ目の EXCEPT で「stores にだけある店舗名」、2 つ目の EXCEPT で「sales にだけある店舗名」を求め、UNION ALL でつないでいます。
- 「ある場所」の列も EXCEPT で比べられるので、両側に同じ文字列を書いています。
- 括弧がないと、UNION と EXCEPT は左から順に処理されます（README の 5 節）。括弧で、2 つの EXCEPT を先に計算させています。
- 3-2 の Q3-2-25（FULL JOIN）と同じ結果です。

## Q3-6-14 ★★

```sql
SELECT s.id, s.payment, t.label
FROM sales AS s
JOIN (VALUES ('cash', '現金'), ('card', 'カード'), ('qr', 'QR決済')) AS t (code, label)
  ON t.code = s.payment
WHERE s.id BETWEEN 1 AND 10
ORDER BY s.id;
```

実行結果:

```
 id | payment | label  
----+---------+--------
  1 | card    | カード
  2 | card    | カード
  3 | qr      | QR決済
  4 | card    | カード
  5 | card    | カード
  6 | qr      | QR決済
  7 | cash    | 現金
  8 | cash    | 現金
  9 | cash    | 現金
 10 | cash    | 現金
(10 rows)
```

- VALUES の表は、FROM 句のサブクエリと同じように JOIN できます。1-7 の Q1-7-13 では CASE で日本語にしました。対応表を VALUES（またはテーブル）で持つと、対応を 1 か所にまとめられます。

## Q3-6-15 ★★

```sql
SELECT to_char(ordered_at, 'YYYY-MM') AS 月, '注文' AS 種類, count(*) AS 件数
FROM orders
WHERE ordered_at >= '2026-04-01'
GROUP BY to_char(ordered_at, 'YYYY-MM')
UNION ALL
SELECT to_char(sold_on, 'YYYY-MM'), '売上', count(*)
FROM sales
GROUP BY to_char(sold_on, 'YYYY-MM')
ORDER BY 月, 種類;
```

実行結果:

```
   月    | 種類 | 件数 
---------+------+------
 2026-04 | 売上 |   35
 2026-04 | 注文 |    4
 2026-05 | 売上 |   41
 2026-05 | 注文 |    5
 2026-06 | 売上 |   44
 2026-06 | 注文 |    6
(6 rows)
```

- それぞれの問い合わせで GROUP BY を使い、結果を UNION ALL で縦に積んでいます。
- 「種類」の列で、どちらの問い合わせの行かを区別しています。
- ORDER BY の `種類` は文字列の並び順なので、「売上」が「注文」より先になっています（照合順序、1-4）。
- 最後の ORDER BY には、最初の問い合わせの列名（月、種類）を書きます。

## Q3-6-16 ★★

```sql
SELECT prefecture FROM stores
UNION
SELECT prefecture FROM customers WHERE id <= 5
INTERSECT
SELECT prefecture FROM customers WHERE id BETWEEN 11 AND 15
ORDER BY prefecture;
```

実行結果:

```
 prefecture 
------------
 大阪府
 愛知県
 東京都
 神奈川県
 福岡県
(5 rows)
```

```sql
(SELECT prefecture FROM stores
 UNION
 SELECT prefecture FROM customers WHERE id <= 5)
INTERSECT
SELECT prefecture FROM customers WHERE id BETWEEN 11 AND 15
ORDER BY prefecture;
```

実行結果:

```
 prefecture 
------------
 愛知県
 東京都
 神奈川県
(3 rows)
```

- 括弧がないと、INTERSECT が UNION より先に結び付きます（公式ドキュメント「Queries」の Combining Queries）。1 つ目は「stores の都道府県（東京都・大阪府・福岡県）UNION（顧客 1〜5 と顧客 11〜15 の両方にある都道府県）」で、5 行です。
- 2 つ目は、括弧で UNION を先に計算し、その結果と顧客 11〜15 の都道府県（神奈川県・東京都・愛知県・京都府）の INTERSECT を取っています。顧客 11〜15 にいない大阪府と福岡県が消えて、3 行です。
- 最後の ORDER BY は、どちらも集合演算の結果全体に働きます。

## Q3-6-17 ★★★

```sql
SELECT t.customer_id, count(*) AS 残った行数
FROM (SELECT customer_id FROM orders
      EXCEPT ALL
      SELECT customer_id FROM orders WHERE status = 'cancelled') AS t
GROUP BY t.customer_id
ORDER BY t.customer_id;
```

実行結果:

```
 customer_id | 残った行数 
-------------+------------
           1 |          5
           2 |          5
           3 |          3
           4 |          4
           5 |          2
           6 |          4
           7 |          3
           8 |          4
           9 |          1
          10 |          3
          11 |          2
          12 |          5
          13 |          2
          14 |          1
          15 |          2
          17 |          7
(16 rows)
```

```sql
SELECT t.customer_id, count(*) AS 残った行数
FROM (SELECT customer_id FROM orders
      EXCEPT
      SELECT customer_id FROM orders WHERE status = 'cancelled') AS t
GROUP BY t.customer_id
ORDER BY t.customer_id;
```

実行結果:

```
 customer_id | 残った行数 
-------------+------------
           2 |          1
           3 |          1
           4 |          1
           5 |          1
           6 |          1
           7 |          1
           9 |          1
          11 |          1
          13 |          1
          14 |          1
          15 |          1
(11 rows)
```

- EXCEPT ALL は、重複した行を数として扱います。顧客 1 は注文が 6 件、キャンセルが 1 件なので、6 − 1 = 5 行が残ります。結果は、顧客ごとのキャンセル以外の注文件数と同じになります。
- 顧客 16 は注文 2 件がどちらもキャンセルなので、すべて引かれて残りません。
- EXCEPT（ALL なし）は、重複を除いた「顧客 id の集合」どうしの差です。キャンセルを 1 件でもした顧客は、右側に顧客 id があるので、すべて消えます。残るのは、キャンセルを 1 件もしていない顧客で、それぞれ 1 行です。

## Q3-6-18 ★★★

```sql
(SELECT name AS 商品名, price AS 価格, '最高' AS 区分
 FROM products
 ORDER BY price DESC
 LIMIT 1)
UNION ALL
(SELECT name, price, '最安'
 FROM products
 ORDER BY price
 LIMIT 1);
```

実行結果:

```
         商品名          | 価格  | 区分 
-------------------------+-------+------
 メカニカルキーボード K1 | 24800 | 最高
 緑茶 500ml              |   150 | 最安
(2 rows)
```

- それぞれの問い合わせを括弧で囲むと、その中に ORDER BY と LIMIT を書けます（公式ドキュメント「Queries」の Combining Queries）。
- 括弧がないと、LIMIT は UNION の結果全体に働きます（README の 4 節）。
- 最高価格・最安値の商品が 2 つ以上あるときに、すべて出したい場合は、3-4 のサブクエリ（`price = (SELECT max(price) ...)`）を使います。

## Q3-6-19 ★★★

```sql
SELECT id FROM customers
EXCEPT
SELECT referrer_id FROM customers
ORDER BY id;
```

実行結果:

```
 id 
----
  4
  5
  7
  8
  9
 11
 12
 13
 14
 15
 16
 17
 18
 19
 20
(15 rows)
```

- 15 行で、3-5 の Q3-5-11 と同じ結果です。
- EXCEPT は、右側の結果にある行を「重複した行」として取り除きます。重複かどうかは DISTINCT と同じように判定され（公式ドキュメント「Queries」の Combining Queries）、`<>` の比較ではありません。右側の NULL の行は、左側のどの id とも同じ行ではないので、何も取り除きません。
- NOT IN は `id <> 1 AND ... AND id <> NULL` という比較なので、NULL が 1 つあると全体が true になりませんでした（3-5 の README の 4 節）。

## Q3-6-20 ★★★

```sql
SELECT m.month, count(s.id) AS 売上件数
FROM (VALUES (date '2026-04-01'), (date '2026-05-01'), (date '2026-06-01')) AS m (month)
LEFT JOIN sales AS s ON s.store = '新宿店'
                    AND date_trunc('month', s.sold_on)::date = m.month
GROUP BY m.month
ORDER BY m.month;
```

実行結果:

```
   month    | 売上件数 
------------+----------
 2026-04-01 |        0
 2026-05-01 |        0
 2026-06-01 |        0
(3 rows)
```

- VALUES の値に `date '2026-04-01'` と型を付けています。
- 型を付けないと、VALUES の列の型は UNION と同じ規則で決まり、すべて型の決まっていない文字列の定数（unknown）なので text になります（公式ドキュメント「UNION, CASE, and Related Constructs」の「すべての入力が unknown なら text とする」）。text と date は `=` で比べられないので、下のようにエラーになります。
- 新宿店は売上がないので、3 か月とも 0 です。店舗の条件は ON に書きます（3-2 の 6 節）。

```sql
SELECT m.month, count(s.id) AS 売上件数
FROM (VALUES ('2026-04-01'), ('2026-05-01'), ('2026-06-01')) AS m (month)
LEFT JOIN sales AS s ON s.store = '新宿店'
                    AND date_trunc('month', s.sold_on)::date = m.month
GROUP BY m.month
ORDER BY m.month;
```

実行結果:

```
ERROR:  operator does not exist: date = text
LINE 4: ...          AND date_trunc('month', s.sold_on)::date = m.month
                                                              ^
HINT:  No operator matches the given name and argument types. You might need to add explicit type casts.
```
