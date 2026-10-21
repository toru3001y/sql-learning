# 3-3 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q3-3-01 ★

```sql
SELECT c.name AS 顧客名, r.name AS 紹介者名
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
ORDER BY c.id;
```

実行結果:

```
   顧客名    |  紹介者名   
-------------+-------------
 鈴木 花子   | 山田 太郎
 高橋 美咲   | 鈴木 花子
 伊藤 さくら | 山田 太郎
 加藤 愛     | 佐藤 健
 松本 蓮     | 伊藤 さくら
 林 結衣     | 加藤 愛
(6 rows)
```

- c（紹介された顧客）の referrer_id と、r（紹介者）の id を結合しています。
- INNER JOIN なので、紹介者がいない顧客（referrer_id が NULL）は、相手がなく消えます。

## Q3-3-02 ★

```sql
SELECT c.id, c.name AS 顧客名, r.name AS 紹介者名
FROM customers AS c
LEFT JOIN customers AS r ON r.id = c.referrer_id
ORDER BY c.id;
```

実行結果:

```
 id |   顧客名    |  紹介者名   
----+-------------+-------------
  1 | 山田 太郎   | (null)
  2 | 鈴木 花子   | 山田 太郎
  3 | 佐藤 健     | (null)
  4 | 高橋 美咲   | 鈴木 花子
  5 | 田中 一郎   | (null)
  6 | 伊藤 さくら | 山田 太郎
  7 | 渡辺 翔     | (null)
  8 | 中村 由美   | (null)
  9 | 小林 大輔   | (null)
 10 | 加藤 愛     | 佐藤 健
 11 | 吉田 拓海   | (null)
 12 | 山本 真理   | (null)
 13 | 松本 蓮     | 伊藤 さくら
 14 | 井上 陽菜   | (null)
 15 | 佐藤 健     | (null)
 16 | 木村 修     | (null)
 17 | 林 結衣     | 加藤 愛
 18 | 清水 悠斗   | (null)
 19 | 森 美月     | (null)
 20 | 池田 誠     | (null)
(20 rows)
```

## Q3-3-03 ★

```sql
SELECT c.name AS カテゴリ名, p.name AS 親カテゴリ名
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
ORDER BY c.id;
```

実行結果:

```
 カテゴリ名 | 親カテゴリ名 
------------+--------------
 家電       | (null)
 PC周辺機器 | 家電
 キーボード | PC周辺機器
 マウス     | PC周辺機器
 ケーブル   | PC周辺機器
 書籍       | (null)
 技術書     | 書籍
 食品       | (null)
 飲料       | 食品
 菓子       | 食品
(10 rows)
```

- 最上位のカテゴリ（家電・書籍・食品）は親がないので、LEFT JOIN で親カテゴリ名が NULL になります。

## Q3-3-04 ★

```sql
SELECT c.id, c.name
FROM categories AS c
JOIN categories AS p ON p.id = c.parent_id
WHERE p.name = '食品';
```

実行結果:

```
 id | name 
----+------
  9 | 飲料
 10 | 菓子
(2 rows)
```

## Q3-3-05 ★

```sql
SELECT st.name, m.month
FROM stores AS st
CROSS JOIN months AS m
WHERE m.month BETWEEN '2026-04-01' AND '2026-06-01'
ORDER BY st.id, m.month;
```

実行結果:

```
  name  |   month    
--------+------------
 渋谷店 | 2026-04-01
 渋谷店 | 2026-05-01
 渋谷店 | 2026-06-01
 梅田店 | 2026-04-01
 梅田店 | 2026-05-01
 梅田店 | 2026-06-01
 博多店 | 2026-04-01
 博多店 | 2026-05-01
 博多店 | 2026-06-01
 新宿店 | 2026-04-01
 新宿店 | 2026-05-01
 新宿店 | 2026-06-01
(12 rows)
```

- 店舗 4 つ × 月 3 つで、12 行です。
- WHERE は CROSS JOIN の後に処理されるので、「4 × 18 = 72 行を作ってから、3 か月分の 12 行に絞る」という意味になります（2-4 の処理の順序）。

## Q3-3-06 ★

```sql
SELECT count(*) AS 行数
FROM stores
CROSS JOIN price_ranges;
```

実行結果:

```
 行数 
------
   16
(1 row)
```

```sql
SELECT count(*) AS 行数
FROM stores, price_ranges;
```

実行結果:

```
 行数 
------
   16
(1 row)
```

- どちらも 4 × 4 = 16 行です。`FROM T1, T2` は `FROM T1 CROSS JOIN T2` と同じです（公式ドキュメント「Queries」の Joined Tables）。

## Q3-3-07 ★

```sql
SELECT customers.name, customers.name
FROM customers
JOIN customers ON customers.id = customers.referrer_id;
```

実行結果:

```
ERROR:  table name "customers" specified more than once
```

- 同じテーブル名が FROM に 2 回出てくるので、どちらの customers を指しているのかが決まらず、エラーになります。
- 直し方: それぞれに別名を付けます（Q3-3-01）。自己結合では別名が必須です（公式ドキュメント「Queries」の Table and Column Aliases）。

## Q3-3-08 ★

```sql
SELECT c.name AS 顧客名, c.prefecture AS 顧客の都道府県,
       r.name AS 紹介者名, r.prefecture AS 紹介者の都道府県
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
ORDER BY c.id;
```

実行結果:

```
   顧客名    | 顧客の都道府県 |  紹介者名   | 紹介者の都道府県 
-------------+----------------+-------------+------------------
 鈴木 花子   | 東京都         | 山田 太郎   | 東京都
 高橋 美咲   | 神奈川県       | 鈴木 花子   | 東京都
 伊藤 さくら | 東京都         | 山田 太郎   | 東京都
 加藤 愛     | 大阪府         | 佐藤 健     | 大阪府
 松本 蓮     | 愛知県         | 伊藤 さくら | 東京都
 林 結衣     | 大阪府         | 加藤 愛     | 大阪府
(6 rows)
```

- 同じ列名（prefecture）でも、別名（c と r）で、どちらの行の値かを区別できます。

## Q3-3-09 ★★

```sql
SELECT r.id, r.name, count(c.id) AS 紹介した人数
FROM customers AS r
LEFT JOIN customers AS c ON c.referrer_id = r.id
GROUP BY r.id
ORDER BY r.id;
```

実行結果:

```
 id |    name     | 紹介した人数 
----+-------------+--------------
  1 | 山田 太郎   |            2
  2 | 鈴木 花子   |            1
  3 | 佐藤 健     |            1
  4 | 高橋 美咲   |            0
  5 | 田中 一郎   |            0
  6 | 伊藤 さくら |            1
  7 | 渡辺 翔     |            0
  8 | 中村 由美   |            0
  9 | 小林 大輔   |            0
 10 | 加藤 愛     |            1
 11 | 吉田 拓海   |            0
 12 | 山本 真理   |            0
 13 | 松本 蓮     |            0
 14 | 井上 陽菜   |            0
 15 | 佐藤 健     |            0
 16 | 木村 修     |            0
 17 | 林 結衣     |            0
 18 | 清水 悠斗   |            0
 19 | 森 美月     |            0
 20 | 池田 誠     |            0
(20 rows)
```

- 紹介者の側（r）を左に置いて LEFT JOIN し、紹介した顧客（c）の id を数えています。紹介していない顧客は `count(c.id)` が 0 になります（3-2 の 3 節）。
- 典型的な誤答: `count(*)`。紹介していない顧客も LEFT JOIN で 1 行残るので、1 になります。

## Q3-3-10 ★★

```sql
SELECT c.name AS 顧客名, r.name AS 紹介者名, c.prefecture
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
WHERE c.prefecture = r.prefecture
ORDER BY c.id;
```

実行結果:

```
   顧客名    | 紹介者名  | prefecture 
-------------+-----------+------------
 鈴木 花子   | 山田 太郎 | 東京都
 伊藤 さくら | 山田 太郎 | 東京都
 加藤 愛     | 佐藤 健   | 大阪府
 林 結衣     | 加藤 愛   | 大阪府
(4 rows)
```

- 条件 `c.prefecture = r.prefecture` は、ON に書いても同じ結果です。内部結合では、ON と WHERE のどちらに書いても結果は変わりません（3-2 の 6 節）。

## Q3-3-11 ★★

```sql
SELECT c.name AS カテゴリ名, g.name AS 親の親
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
LEFT JOIN categories AS g ON g.id = p.parent_id
ORDER BY c.id;
```

実行結果:

```
 カテゴリ名 | 親の親 
------------+--------
 家電       | (null)
 PC周辺機器 | (null)
 キーボード | 家電
 マウス     | 家電
 ケーブル   | 家電
 書籍       | (null)
 技術書     | (null)
 食品       | (null)
 飲料       | (null)
 菓子       | (null)
(10 rows)
```

- 親（p）を経由して、親の親（g）をたどっています。
- 2 つ目の JOIN も LEFT JOIN にしないと、親がないカテゴリ（p が NULL）の行が消えます（3-2 の 7 節）。

## Q3-3-12 ★★

```sql
SELECT a.name AS 顧客1, b.name AS 顧客2
FROM customers AS a
JOIN customers AS b ON b.prefecture = a.prefecture AND a.id < b.id
WHERE a.prefecture = '東京都'
ORDER BY a.id, b.id;
```

実行結果:

```
    顧客1    |    顧客2    
-------------+-------------
 山田 太郎   | 鈴木 花子
 山田 太郎   | 伊藤 さくら
 山田 太郎   | 山本 真理
 山田 太郎   | 佐藤 健
 山田 太郎   | 清水 悠斗
 鈴木 花子   | 伊藤 さくら
 鈴木 花子   | 山本 真理
 鈴木 花子   | 佐藤 健
 鈴木 花子   | 清水 悠斗
 伊藤 さくら | 山本 真理
 伊藤 さくら | 佐藤 健
 伊藤 さくら | 清水 悠斗
 山本 真理   | 佐藤 健
 山本 真理   | 清水 悠斗
 佐藤 健     | 清水 悠斗
(15 rows)
```

行数の比較:

```sql
SELECT count(*) FILTER (WHERE a.id < b.id) AS "a.id < b.id",
       count(*) FILTER (WHERE a.id <> b.id) AS "a.id <> b.id",
       count(*) AS 条件なし
FROM customers AS a
JOIN customers AS b ON b.prefecture = a.prefecture
WHERE a.prefecture = '東京都';
```

実行結果:

```
 a.id < b.id | a.id <> b.id | 条件なし 
-------------+--------------+----------
          15 |           30 |       36
(1 row)
```

- 東京都の顧客は 6 人です。
  - 条件なし: 6 × 6 = 36 行。自分自身とのペア（6 行）を含みます。
  - `a.id <> b.id`: 自分自身を除いた 30 行。「山田と鈴木」「鈴木と山田」のように、順序だけが違う同じペアが 2 回ずつ出ます。
  - `a.id < b.id`: 30 ÷ 2 = 15 行。各ペアが 1 回だけ出ます。
- 別名に `.` や `<` を含むので、ダブルクォートで囲んでいます（1-1）。

## Q3-3-13 ★★

```sql
SELECT a.name AS 商品1, b.name AS 商品2, a.price
FROM products AS a
JOIN products AS b ON b.price = a.price AND a.id < b.id
ORDER BY a.price, a.id;
```

実行結果:

```
             商品1              |          商品2           | price 
--------------------------------+--------------------------+-------
 Lightning - usb-c 変換ケーブル | キーボード用パームレスト |  1980
 静音キーボード S2              | ゲーミングマウス G5      |  9800
(2 rows)
```

- 2-2 で GROUP BY すると、同じ価格の商品があることは分かっても、どの商品どうしかは 1 行では分かりませんでした。自己結合なら、ペアとして並べられます。

## Q3-3-14 ★★

```sql
SELECT st.name, m.month, count(s.id) AS 売上件数
FROM stores AS st
CROSS JOIN months AS m
LEFT JOIN sales AS s ON s.store = st.name
                   AND date_trunc('month', s.sold_on)::date = m.month
WHERE m.month >= '2026-04-01'
GROUP BY st.name, m.month
ORDER BY st.name, m.month;
```

実行結果:

```
  name  |   month    | 売上件数 
--------+------------+----------
 博多店 | 2026-04-01 |        6
 博多店 | 2026-05-01 |        3
 博多店 | 2026-06-01 |        7
 新宿店 | 2026-04-01 |        0
 新宿店 | 2026-05-01 |        0
 新宿店 | 2026-06-01 |        0
 梅田店 | 2026-04-01 |        7
 梅田店 | 2026-05-01 |       15
 梅田店 | 2026-06-01 |        9
 渋谷店 | 2026-04-01 |       12
 渋谷店 | 2026-05-01 |       11
 渋谷店 | 2026-06-01 |       12
(12 rows)
```

- README の 6 節と同じ形で、件数を数えています。0 件にするため、`count(*)` ではなく `count(s.id)` を使います。

## Q3-3-15 ★★

```sql
SELECT c.name AS 顧客名, r.name AS 紹介者名, rr.name AS 紹介者の紹介者名
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
JOIN customers AS rr ON rr.id = r.referrer_id
ORDER BY c.id;
```

実行結果:

```
  顧客名   |  紹介者名   | 紹介者の紹介者名 
-----------+-------------+------------------
 高橋 美咲 | 鈴木 花子   | 山田 太郎
 松本 蓮   | 伊藤 さくら | 山田 太郎
 林 結衣   | 加藤 愛     | 佐藤 健
(3 rows)
```

- customers を 3 回使っています。別名ごとに、別の行を指せます。
- 「2 段上の紹介者がいる顧客」だけを出すので、どちらも INNER JOIN です。

## Q3-3-16 ★★

```sql
SELECT count(*)
FROM orders, customers;
```

実行結果:

```
 count 
-------
  1200
(1 row)
```

- 60 × 20 = 1,200 行です。結合の条件がないので、すべての注文とすべての顧客の組み合わせ（直積）になっています（README の 5 節）。
- 直し方: 結合の条件を書きます。

```sql
SELECT count(*)
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id;
```

実行結果:

```
 count 
-------
    60
(1 row)
```

- 60 行（注文の件数）になります。
- カンマで書く場合は、`FROM orders AS o, customers AS c WHERE c.id = o.customer_id` と、WHERE に結合の条件を書きます。条件を書き忘れても SQL としては正しいのでエラーにならず、気付きにくい点に注意が必要です。JOIN ... ON で書くと、ON を書き忘れたときに構文エラーになります（ON を省略できるのは CROSS JOIN と NATURAL JOIN だけ）。

```sql
SELECT count(*)
FROM orders AS o
JOIN customers AS c;
```

実行結果:

```
ERROR:  syntax error at or near ";"
LINE 3: JOIN customers AS c;
                           ^
```

## Q3-3-17 ★★★

```sql
SELECT r.name AS 紹介者名, sum(oi.quantity * oi.unit_price) AS 購入金額
FROM customers AS r
JOIN customers AS c ON c.referrer_id = r.id
JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY r.id
ORDER BY 購入金額 DESC;
```

実行結果:

```
  紹介者名   | 購入金額 
-------------+----------
 加藤 愛     |   174340
 山田 太郎   |   144980
 鈴木 花子   |    42920
 佐藤 健     |    31040
 伊藤 さくら |    22220
(5 rows)
```

- 紹介者（r）→ 紹介された顧客（c）→ 注文（o）→ 明細（oi）の順にたどっています。
- 紹介者ごとに集計するので、GROUP BY は r.id です。

## Q3-3-18 ★★★

```sql
SELECT a.customer_id, a.id AS 前の注文, b.id AS 後の注文,
       b.ordered_at::date - a.ordered_at::date AS 日数
FROM orders AS a
JOIN orders AS b ON b.customer_id = a.customer_id
                AND b.ordered_at > a.ordered_at
                AND b.ordered_at <= a.ordered_at + interval '70 days'
ORDER BY a.customer_id, a.id, b.id;
```

実行結果:

```
 customer_id | 前の注文 | 後の注文 | 日数 
-------------+----------+----------+------
           1 |        1 |        8 |   69
           8 |        6 |       12 |   61
          17 |        3 |        9 |   61
          17 |       43 |       51 |   69
          17 |       51 |       60 |   51
(5 rows)
```

- 同じ顧客（`b.customer_id = a.customer_id`）で、b が a より後（`b.ordered_at > a.ordered_at`）かつ 70 日以内の組み合わせを作っています。
- `date - date` は、経過した日数（integer）になります（公式ドキュメント「Date/Time Functions and Operators」の演算子の表）。`::date` で日時を日付にしてから引いています。
- 注文 39 と 40 は日時が同じなので、`b.ordered_at > a.ordered_at` にならず、この結果には出ません。

## Q3-3-19 ★★★

```sql
SELECT c.id,
       CASE WHEN g.id IS NOT NULL THEN g.name || ' > ' || p.name || ' > ' || c.name
            WHEN p.id IS NOT NULL THEN p.name || ' > ' || c.name
            ELSE c.name
       END AS 階層
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
LEFT JOIN categories AS g ON g.id = p.parent_id
ORDER BY c.id;
```

実行結果:

```
 id |              階層              
----+--------------------------------
  1 | 家電
  2 | 家電 > PC周辺機器
  3 | 家電 > PC周辺機器 > キーボード
  4 | 家電 > PC周辺機器 > マウス
  5 | 家電 > PC周辺機器 > ケーブル
  6 | 書籍
  7 | 書籍 > 技術書
  8 | 食品
  9 | 食品 > 飲料
 10 | 食品 > 菓子
(10 rows)
```

- `||` は、どれか 1 つでも NULL だと結果が NULL になります（1-6）。親や親の親がないカテゴリで NULL にならないよう、CASE で段の数ごとに分けています。
- 別解: `concat(g.name || ' > ', p.name || ' > ', c.name)`。`g.name || ' > '` は g.name が NULL なら NULL になり、concat は NULL を無視して連結します（1-6）。

```sql
SELECT c.id,
       concat(g.name || ' > ', p.name || ' > ', c.name) AS 階層
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
LEFT JOIN categories AS g ON g.id = p.parent_id
ORDER BY c.id;
```

実行結果:

```
 id |              階層              
----+--------------------------------
  1 | 家電
  2 | 家電 > PC周辺機器
  3 | 家電 > PC周辺機器 > キーボード
  4 | 家電 > PC周辺機器 > マウス
  5 | 家電 > PC周辺機器 > ケーブル
  6 | 書籍
  7 | 書籍 > 技術書
  8 | 食品
  9 | 食品 > 飲料
 10 | 食品 > 菓子
(10 rows)
```

## Q3-3-20 ★★★

```sql
SELECT a.product_id AS 商品1のid, pa.name AS 商品1,
       b.product_id AS 商品2のid, pb.name AS 商品2,
       count(*) AS 回数
FROM order_items AS a
JOIN order_items AS b ON b.order_id = a.order_id AND a.product_id < b.product_id
JOIN products AS pa ON pa.id = a.product_id
JOIN products AS pb ON pb.id = b.product_id
GROUP BY a.product_id, pa.name, b.product_id, pb.name
ORDER BY 回数 DESC, a.product_id, b.product_id
LIMIT 5;
```

実行結果:

```
 商品1のid |          商品1          | 商品2のid |          商品2           | 回数 
-----------+-------------------------+-----------+--------------------------+------
        10 | USB-C ケーブル 2m       |        23 | 果汁100%オレンジジュース |    3
        10 | USB-C ケーブル 2m       |        28 | 炭酸水 500ml 24本        |    3
        11 | HDMI ケーブル 2m        |        23 | 果汁100%オレンジジュース |    3
         1 | メカニカルキーボード K1 |         8 | 有線マウス W0            |    2
         2 | 静音キーボード S2       |        10 | USB-C ケーブル 2m        |    2
(5 rows)
```

- 同じ注文（`b.order_id = a.order_id`）の明細どうしを自己結合し、`a.product_id < b.product_id` で、同じ商品どうしと順序違いを除いています（README の 4 節）。
- ペアごとにグループ化して数えると、「一緒に買われた回数」になります。
- 同じ注文に同じ商品が 2 行入っていると、ペアの数え方が変わります。今のデータで確かめるには、`SELECT order_id, product_id, count(*) FROM order_items GROUP BY order_id, product_id HAVING count(*) > 1` で、そうした明細がないかを調べます。

```sql
SELECT order_id, product_id, count(*)
FROM order_items
GROUP BY order_id, product_id
HAVING count(*) > 1;
```

実行結果:

```
 order_id | product_id | count 
----------+------------+-------
(0 rows)
```

- 0 行なので、今のデータでは、同じ注文に同じ商品が 2 行入っていることはありません。
