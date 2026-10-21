# 3-5 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q3-5-01 ★

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
ORDER BY c.id;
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

- 3-4 の Q3-4-04（IN）と同じ結果です。

## Q3-5-02 ★

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
 18 | 清水 悠斗
 19 | 森 美月
 20 | 池田 誠
(3 rows)
```

## Q3-5-03 ★

```sql
SELECT p.id, p.name
FROM products AS p
WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id)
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

## Q3-5-04 ★

```sql
SELECT c.id, c.name
FROM categories AS c
WHERE EXISTS (SELECT 1 FROM products AS p WHERE p.category_id = c.id)
ORDER BY c.id;
```

実行結果:

```
 id |    name    
----+------------
  2 | PC周辺機器
  3 | キーボード
  4 | マウス
  5 | ケーブル
  7 | 技術書
  9 | 飲料
(6 rows)
```

## Q3-5-05 ★

```sql
SELECT st.name
FROM stores AS st
WHERE EXISTS (SELECT 1 FROM sales AS s WHERE s.store = st.name)
ORDER BY st.id;
```

実行結果:

```
  name  
--------
 渋谷店
 梅田店
 博多店
(3 rows)
```

- 渋谷店には 35 件の売上がありますが、EXISTS なので 1 行です（README の 3 節）。

## Q3-5-06 ★

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o
              WHERE o.customer_id = c.id AND o.status = 'cancelled')
ORDER BY c.id;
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

- サブクエリの WHERE には、結合の条件（`o.customer_id = c.id`）と、絞り込みの条件（`o.status = 'cancelled'`）の両方を書きます。

## Q3-5-07 ★

```sql
SELECT c.id, c.name
FROM categories AS c
WHERE EXISTS (SELECT 1 FROM categories AS ch WHERE ch.parent_id = c.id)
ORDER BY c.id;
```

実行結果:

```
 id |    name    
----+------------
  1 | 家電
  2 | PC周辺機器
  6 | 書籍
  8 | 食品
(4 rows)
```

- 同じテーブルなので、外側（c）とサブクエリ（ch）で別名を分けています（3-3 の自己結合と同じ考え方）。

## Q3-5-08 ★

```sql
SELECT r.id, r.name
FROM customers AS r
WHERE EXISTS (SELECT 1 FROM customers AS c WHERE c.referrer_id = r.id)
ORDER BY r.id;
```

実行結果:

```
 id |    name     
----+-------------
  1 | 山田 太郎
  2 | 鈴木 花子
  3 | 佐藤 健
  6 | 伊藤 さくら
 10 | 加藤 愛
(5 rows)
```

## Q3-5-09 ★★

```sql
SELECT p.id, p.name
FROM products AS p
WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id)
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

```sql
SELECT p.id, p.name
FROM products AS p
WHERE p.id NOT IN (SELECT oi.product_id FROM order_items AS oi)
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

```sql
SELECT p.id, p.name
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
WHERE oi.order_id IS NULL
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

- 3 つとも同じ結果です。
- NOT IN でも正しく動くのは、order_items.product_id が NOT NULL の列で、サブクエリの結果に NULL が入らないからです。NULL が入りうる列では、Q3-5-10 のようになります。

## Q3-5-10 ★★

```sql
SELECT id, name
FROM customers
WHERE id NOT IN (SELECT referrer_id FROM customers);
```

実行結果:

```
 id | name 
----+------
(0 rows)
```

- サブクエリの結果には、紹介者 id（1, 2, 3, 6, 10 など）のほかに、紹介者がいない顧客の NULL が含まれます。
- NOT IN は、等しい値がなく、右側に NULL が 1 つでもあると、true ではなく NULL になります（公式ドキュメント「Subquery Expressions」の NOT IN）。すべての顧客で条件が NULL になり、WHERE で 1 行も残りません。
- 実際に、サブクエリに NULL が含まれることを確かめます。

```sql
SELECT count(*) AS 行数, count(referrer_id) AS "NULLでない行数"
FROM customers;
```

実行結果:

```
 行数 | NULLでない行数 
------+----------------
   20 |              6
(1 row)
```

- 20 行のうち、14 行が NULL です。

## Q3-5-11 ★★

```sql
SELECT id, name
FROM customers
WHERE id NOT IN (SELECT referrer_id FROM customers WHERE referrer_id IS NOT NULL)
ORDER BY id;
```

実行結果:

```
 id |   name    
----+-----------
  4 | 高橋 美咲
  5 | 田中 一郎
  7 | 渡辺 翔
  8 | 中村 由美
  9 | 小林 大輔
 11 | 吉田 拓海
 12 | 山本 真理
 13 | 松本 蓮
 14 | 井上 陽菜
 15 | 佐藤 健
 16 | 木村 修
 17 | 林 結衣
 18 | 清水 悠斗
 19 | 森 美月
 20 | 池田 誠
(15 rows)
```

```sql
SELECT r.id, r.name
FROM customers AS r
WHERE NOT EXISTS (SELECT 1 FROM customers AS c WHERE c.referrer_id = r.id)
ORDER BY r.id;
```

実行結果:

```
 id |   name    
----+-----------
  4 | 高橋 美咲
  5 | 田中 一郎
  7 | 渡辺 翔
  8 | 中村 由美
  9 | 小林 大輔
 11 | 吉田 拓海
 12 | 山本 真理
 13 | 松本 蓮
 14 | 井上 陽菜
 15 | 佐藤 健
 16 | 木村 修
 17 | 林 結衣
 18 | 清水 悠斗
 19 | 森 美月
 20 | 池田 誠
(15 rows)
```

- どちらも 15 人です（20 人から、紹介者になっている 5 人を除いた人数）。
- NOT EXISTS では、`c.referrer_id = r.id` が NULL になる行はサブクエリの結果に入らないだけなので、NULL の影響を受けません。

## Q3-5-12 ★★

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o
                  WHERE o.customer_id = c.id AND o.ordered_at >= '2026-01-01')
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
 16 | 木村 修
 18 | 清水 悠斗
 19 | 森 美月
 20 | 池田 誠
(4 rows)
```

- 3-2 の Q3-2-17 と同じ結果です。
- LEFT JOIN では、日付の条件を ON に書くか WHERE に書くかで結果が変わりました。NOT EXISTS なら、条件をすべてサブクエリの WHERE に書けばよいので、間違えにくくなります。

## Q3-5-13 ★★

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
  AND NOT EXISTS (SELECT 1 FROM orders AS o
                  WHERE o.customer_id = c.id AND o.status <> 'cancelled')
ORDER BY c.id;
```

実行結果:

```
 id |  name   
----+---------
 16 | 木村 修
(1 row)
```

- 「注文がある」（EXISTS）と「キャンセル以外の注文がない」（NOT EXISTS）を AND で組み合わせています。
- EXISTS の条件を外すと、注文が 1 件もない顧客 18〜20 も「キャンセル以外の注文がない」ので、結果に入ってしまいます。

## Q3-5-14 ★★

```sql
SELECT count(*) AS 行数
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
WHERE o.status = 'cancelled';
```

実行結果:

```
 行数 
------
    7
(1 row)
```

```sql
SELECT count(*) AS 行数
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o
              WHERE o.customer_id = c.id AND o.status = 'cancelled');
```

実行結果:

```
 行数 
------
    6
(1 row)
```

- JOIN は 7 行（キャンセルの注文の件数）、EXISTS は 6 行（キャンセルしたことがある顧客の人数）です。
- 顧客 16 はキャンセルが 2 件あるので、JOIN では 2 行になります。EXISTS は顧客ごとに「あるかどうか」だけを判定するので、1 行です（README の 3 節）。

## Q3-5-15 ★★

```sql
SELECT id, name, referrer_id
FROM customers
WHERE referrer_id NOT IN (1, 2)
ORDER BY id;
```

実行結果:

```
 id |  name   | referrer_id 
----+---------+-------------
 10 | 加藤 愛 |           3
 13 | 松本 蓮 |           6
 17 | 林 結衣 |          10
(3 rows)
```

- 紹介者がいない顧客は referrer_id が NULL です。NOT IN の左側が NULL だと、結果は NULL になります（公式ドキュメント「Row and Array Comparisons」の NOT IN）。`NULL <> 1` が NULL になるのと同じです（1-3）。
- WHERE は true の行だけを残すので、referrer_id が NULL の 14 人は結果に入りません。
- 直し方: NULL の場合を OR で加えます。

```sql
SELECT id, name, referrer_id
FROM customers
WHERE referrer_id NOT IN (1, 2) OR referrer_id IS NULL
ORDER BY id;
```

実行結果:

```
 id |   name    | referrer_id 
----+-----------+-------------
  1 | 山田 太郎 |      (null)
  3 | 佐藤 健   |      (null)
  5 | 田中 一郎 |      (null)
  7 | 渡辺 翔   |      (null)
  8 | 中村 由美 |      (null)
  9 | 小林 大輔 |      (null)
 10 | 加藤 愛   |           3
 11 | 吉田 拓海 |      (null)
 12 | 山本 真理 |      (null)
 13 | 松本 蓮   |           6
 14 | 井上 陽菜 |      (null)
 15 | 佐藤 健   |      (null)
 16 | 木村 修   |      (null)
 17 | 林 結衣   |          10
 18 | 清水 悠斗 |      (null)
 19 | 森 美月   |      (null)
 20 | 池田 誠   |      (null)
(17 rows)
```

- 別解: IS DISTINCT FROM（1-3）は、NULL を 1 つの値として比べるので、NULL の行も true になります。

```sql
SELECT id, name, referrer_id
FROM customers
WHERE referrer_id IS DISTINCT FROM 1 AND referrer_id IS DISTINCT FROM 2
ORDER BY id;
```

実行結果:

```
 id |   name    | referrer_id 
----+-----------+-------------
  1 | 山田 太郎 |      (null)
  3 | 佐藤 健   |      (null)
  5 | 田中 一郎 |      (null)
  7 | 渡辺 翔   |      (null)
  8 | 中村 由美 |      (null)
  9 | 小林 大輔 |      (null)
 10 | 加藤 愛   |           3
 11 | 吉田 拓海 |      (null)
 12 | 山本 真理 |      (null)
 13 | 松本 蓮   |           6
 14 | 井上 陽菜 |      (null)
 15 | 佐藤 健   |      (null)
 16 | 木村 修   |      (null)
 17 | 林 結衣   |          10
 18 | 清水 悠斗 |      (null)
 19 | 森 美月   |      (null)
 20 | 池田 誠   |      (null)
(17 rows)
```

## Q3-5-16 ★★

```sql
SELECT count(*)
FROM customers AS c
WHERE EXISTS (SELECT NULL FROM orders AS o WHERE o.customer_id = c.id);
```

実行結果:

```
 count 
-------
    17
(1 row)
```

```sql
SELECT count(*)
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id);
```

実行結果:

```
 count 
-------
    17
(1 row)
```

- どちらも 17 です。
- EXISTS は、サブクエリが行を返すかどうかだけで結果が決まり、行の中身は関係ありません（公式ドキュメント「Subquery Expressions」の EXISTS）。`SELECT NULL` でも、行が 1 行あれば true です。
- 中身が NULL の行も「1 行ある」ことに変わりはない点に注意してください。

## Q3-5-17 ★★★

```sql
SELECT st.name
FROM stores AS st
WHERE NOT EXISTS (SELECT 1
                  FROM sales AS c
                  WHERE NOT EXISTS (SELECT 1
                                    FROM sales AS s
                                    WHERE s.store = st.name
                                      AND s.category = c.category))
ORDER BY st.id;
```

実行結果:

```
  name  
--------
 渋谷店
 梅田店
(2 rows)
```

- 内側から読みます。
  - 一番内側: 「店舗 st で、分類 c.category の売上がある」
  - 真ん中の NOT EXISTS: 「その売上がない分類がある」（st で売れていない分類が 1 つでもある）
  - 外側の NOT EXISTS: 「st で売れていない分類が 1 つもない」＝「すべての分類が売れている」
- 博多店は書籍の売上がないので、除かれます。新宿店は売上がないので、どの分類も売れていない分類になり、除かれます。
- 別解: 店舗ごとの分類の種類の数が、sales 全体の分類の種類の数と等しい店舗

```sql
SELECT s.store
FROM sales AS s
JOIN stores AS st ON st.name = s.store
GROUP BY s.store
HAVING count(DISTINCT s.category) = (SELECT count(DISTINCT category) FROM sales)
ORDER BY s.store;
```

実行結果:

```
 store  
--------
 梅田店
 渋谷店
(2 rows)
```

## Q3-5-18 ★★★

```sql
SELECT c.name
FROM categories AS c
WHERE EXISTS (SELECT 1
              FROM products AS p
              WHERE p.category_id = c.id
                AND NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id))
ORDER BY c.id;
```

実行結果:

```
    name    
------------
 PC周辺機器
 キーボード
 技術書
(3 rows)
```

- 「このカテゴリの商品で、一度も売れていないものがある」を、EXISTS の中に NOT EXISTS を入れて書いています。

## Q3-5-19 ★★★

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
  AND NOT EXISTS (SELECT 1 FROM orders AS o
                  WHERE o.customer_id = c.id AND o.status <> 'delivered')
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
  3 | 佐藤 健
  9 | 小林 大輔
 13 | 松本 蓮
(3 rows)
```

- 「すべての注文が delivered」は、「delivered 以外の注文が 1 つもない」と言い換えて NOT EXISTS で書きます。
- Q3-5-13 と同じく、EXISTS がないと注文のない顧客も入ります。

## Q3-5-20 ★★★

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1
              FROM orders AS o
              JOIN order_items AS oi ON oi.order_id = o.id
              JOIN products AS p ON p.id = oi.product_id
              WHERE o.customer_id = c.id AND p.category_id = 3)
  AND EXISTS (SELECT 1
              FROM orders AS o
              JOIN order_items AS oi ON oi.order_id = o.id
              JOIN products AS p ON p.id = oi.product_id
              WHERE o.customer_id = c.id AND p.category_id = 4)
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
  3 | 佐藤 健
  4 | 高橋 美咲
  8 | 中村 由美
 10 | 加藤 愛
 12 | 山本 真理
 15 | 佐藤 健
 17 | 林 結衣
(7 rows)
```

- EXISTS のサブクエリの中でも、JOIN を使えます。
- 典型的な誤答: `WHERE p.category_id = 3 AND p.category_id = 4`。1 つの行のカテゴリが 3 と 4 の両方になることはないので、0 行になります。「両方を買った」は、行ごとの条件ではなく、顧客ごとに 2 つの存在を別々に確かめる必要があります。
- 別解: 顧客ごとにグループ化し、買ったカテゴリの種類で判定する

```sql
SELECT o.customer_id
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE p.category_id IN (3, 4)
GROUP BY o.customer_id
HAVING count(DISTINCT p.category_id) = 2
ORDER BY o.customer_id;
```

実行結果:

```
 customer_id 
-------------
           3
           4
           8
          10
          12
          15
          17
(7 rows)
```
