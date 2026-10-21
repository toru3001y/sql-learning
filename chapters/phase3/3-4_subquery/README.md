# 3-4 サブクエリ

## 学習目標

- スカラーサブクエリ（1 行 1 列を返すサブクエリ）を、値の代わりに使える
- IN のサブクエリで、別の問い合わせの結果に含まれる行を絞り込める
- FROM 句のサブクエリで、集計した結果をさらに結合・集計できる
- 相関サブクエリ（外側の行の値を使うサブクエリ）を書ける
- サブクエリが返す行数・列数によるエラーを読み取れる

テーブルの一覧と関係は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. スカラーサブクエリ

括弧で囲んだ SELECT で、ちょうど 1 行 1 列を返すものを、スカラーサブクエリといいます。その 1 つの値が、外側の式の中で使われます（公式ドキュメント「Value Expressions」の Scalar Subqueries）。

```sql
SELECT name, price
FROM products
WHERE price > (SELECT avg(price) FROM products)
ORDER BY price DESC;
```

実行結果:

```
           name            | price 
---------------------------+-------
 メカニカルキーボード K1   | 24800
 モニターアーム            | 19800
 ドッキングステーション    | 15800
 テンキーレスキーボード T3 | 12800
 ゲーミングマウス G5       |  9800
 静音キーボード S2         |  9800
 トラックボール TB         |  7980
(7 rows)
```

- まず `(SELECT avg(price) FROM products)` が平均価格（5173）を返し、それと各商品の価格を比べています。
- WHERE には集約関数を書けません（2-2）が、サブクエリの中なら書けます。サブクエリは、それ自体が独立した 1 つの問い合わせだからです。

SELECT の列にも書けます。

```sql
SELECT name, price, price - (SELECT avg(price) FROM products) AS 平均との差
FROM products
WHERE category_id = 7
ORDER BY price;
```

実行結果:

```
           name           | price |       平均との差       
--------------------------+-------+------------------------
 Docker 入門 旧版         |  2600 | -2573.0000000000000000
 snake_case で書く Python |  2800 | -2373.0000000000000000
 アルゴリズム図鑑         |  2980 | -2193.0000000000000000
 SQL 実践入門             |  3200 | -1973.0000000000000000
 Web API 設計             |  3500 | -1673.0000000000000000
 Java 設計パターン        |  3800 | -1373.0000000000000000
 PostgreSQL 徹底解説      |  4800 |  -373.0000000000000000
(7 rows)
```

スカラーサブクエリには、次の決まりがあります（公式ドキュメント「Value Expressions」の Scalar Subqueries）。

- 2 行以上、または 2 列以上を返すとエラーになります（演習の Q3-4-15）。
- 0 行を返したときはエラーにならず、結果は NULL になります。

## 2. IN のサブクエリ

`式 IN (サブクエリ)` は、サブクエリの結果の中に、式と等しい行があれば true になります。サブクエリは 1 列だけを返す必要があります（公式ドキュメント「Subquery Expressions」の IN）。

```sql
SELECT id, name
FROM customers
WHERE id IN (SELECT customer_id FROM orders WHERE status = 'cancelled')
ORDER BY id;
```

実行結果:

```
 id |   name    
----+-----------
  1 | 山田 太郎
  8 | 中村 由美
 10 | 加藤 愛
 12 | 山本 真理
 16 | 木村 修
 17 | 林 結衣
(6 rows)
```

- キャンセルの注文をしたことがある顧客です。
- 同じことは JOIN でも書けますが、JOIN だと、キャンセルが 2 回ある顧客（16）は 2 行になります。IN は、条件に合うかどうかだけを見るので、顧客ごとに 1 行です。
- NOT IN のサブクエリに NULL が含まれると、思わぬ結果になります。3-5 で扱います。

## 3. 行のサブクエリ

複数の列の組み合わせで IN を使うこともできます。左側を `(列1, 列2)` のように括弧で囲み、サブクエリも同じ数の列を返します（公式ドキュメント「Subquery Expressions」の IN）。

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

- 顧客ごとの最新の注文日時と一致する注文を探しています。
- 顧客 12 は、最新の注文日時の注文が 2 件（39 と 40）あるので、2 行とも出ます。2-3 の DISTINCT ON は 1 行だけを残しましたが、この書き方では同じ日時の注文がすべて残ります。

## 4. FROM 句のサブクエリ

FROM 句にサブクエリを書くと、その結果を 1 つのテーブルのように扱えます（公式ドキュメント「Queries」の Subqueries）。集計した結果をさらに集計したり、結合したりするときに使います。

```sql
SELECT round(avg(t.合計金額)) AS 注文1件あたりの平均金額
FROM (SELECT order_id, sum(quantity * unit_price) AS 合計金額
      FROM order_items
      GROUP BY order_id) AS t;
```

実行結果:

```
 注文1件あたりの平均金額 
-------------------------
                   17087
(1 row)
```

- 内側で注文ごとの合計金額を求め、外側でその平均を求めています。
- 集約関数は入れ子にできないので、サブクエリで 2 段階に分けます。入れ子にするとエラーになります（ドキュメントでは該当する記述を見つけられなかったので、実行結果を根拠にしています）。

```sql
SELECT avg(sum(quantity * unit_price))
FROM order_items
GROUP BY order_id;
```

実行結果:

```
ERROR:  aggregate function calls cannot be nested
LINE 1: SELECT avg(sum(quantity * unit_price))
                   ^
```

- FROM 句のサブクエリの別名（`AS t`）は、SQL 標準では必須です。PostgreSQL では省略できますが、公式ドキュメントでは、他のシステムに移す可能性のある SQL では付けておくのがよいとされています。この教材では付けます。

## 5. 相関サブクエリ

サブクエリの中で、外側の問い合わせの列を参照できます。外側の行ごとに、その値を定数としてサブクエリが評価されます（公式ドキュメント「Value Expressions」の Scalar Subqueries）。このようなサブクエリを相関サブクエリといいます。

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

- 外側の商品 p ごとに、「p と同じカテゴリの最安値」を求め、それと p の価格が等しい商品を残しています。
- 外側と内側で同じテーブルを使うので、別名（p と p2）で区別します。
- 最安値の商品が 2 つあれば、2 つとも出ます。2-3 の DISTINCT ON では、1 つだけが残りました。

SELECT の列に相関サブクエリを書くと、行ごとに別の値を計算できます。

```sql
SELECT c.id, c.name,
       (SELECT count(*) FROM orders AS o WHERE o.customer_id = c.id) AS 注文件数
FROM customers AS c
WHERE c.id >= 16
ORDER BY c.id;
```

実行結果:

```
 id |   name    | 注文件数 
----+-----------+----------
 16 | 木村 修   |        2
 17 | 林 結衣   |        8
 18 | 清水 悠斗 |        0
 19 | 森 美月   |        0
 20 | 池田 誠   |        0
(5 rows)
```

- 注文のない顧客 18〜20 も 0 件になります。集約関数を使ったスカラーサブクエリは、対象が 0 行でも 1 行を返す（count は 0）からです（2-1）。
- 3-2 の LEFT JOIN + GROUP BY と同じ結果です。

## 6. 集計してから結合する

3-1 の Q3-1-22 では、商品と明細を結合してから集計したため、在庫数が膨らみました。FROM 句のサブクエリで、明細を先に集計してから結合すれば、行が増えません。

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

- サブクエリ t は、商品ごとに 1 行です。products と結合しても、商品 1 つにつき 1 行のままなので、在庫数が繰り返し足されることはありません。
- 売れていない商品の在庫も数えるため、LEFT JOIN にしています。

## まとめ

- スカラーサブクエリは 1 行 1 列。2 行以上ならエラー、0 行なら NULL
- `IN (サブクエリ)` は 1 列を返すサブクエリ。複数の列は `(列1, 列2) IN (サブクエリ)` と書く
- FROM 句のサブクエリで、集計の結果をさらに集計・結合できる。別名を付ける
- 相関サブクエリは、外側の行ごとに評価される。「グループごとの最大・最小の行」を、同じ値の行をすべて残して取り出せる
- 1 対多の結合で集計が膨らむときは、「多」の側を先に集計してから結合する

## 参照した公式ドキュメント

- Value Expressions の Scalar Subqueries（1 行 1 列、2 行以上ならエラー、0 行なら NULL、外側の値の参照）
  https://www.postgresql.org/docs/18/sql-expressions.html#SQL-SYNTAX-SCALAR-SUBQUERIES
- Subquery Expressions（IN、行の IN）
  https://www.postgresql.org/docs/18/functions-subquery.html
- Queries: Table Expressions の Subqueries（FROM 句のサブクエリ、別名の扱い）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-SUBQUERIES
