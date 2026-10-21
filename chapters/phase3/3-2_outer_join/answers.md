# 3-2 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q3-2-01 ★

```sql
SELECT c.id, c.name, o.id AS 注文id, o.ordered_at
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE c.id >= 15
ORDER BY c.id, o.id;
```

実行結果:

```
 id |   name    | 注文id |       ordered_at       
----+-----------+--------+------------------------
 15 | 佐藤 健   |     38 | 2026-01-30 08:30:00+09
 15 | 佐藤 健   |     58 | 2026-06-18 18:30:00+09
 16 | 木村 修   |     14 | 2025-05-19 20:30:00+09
 16 | 木村 修   |     31 | 2025-11-28 23:40:00+09
 17 | 林 結衣   |      3 | 2025-01-27 21:05:00+09
 17 | 林 結衣   |      9 | 2025-03-29 16:40:00+09
 17 | 林 結衣   |     17 | 2025-06-17 12:00:00+09
 17 | 林 結衣   |     24 | 2025-09-27 20:45:00+09
 17 | 林 結衣   |     34 | 2025-12-20 10:30:00+09
 17 | 林 結衣   |     43 | 2026-03-01 08:40:00+09
 17 | 林 結衣   |     51 | 2026-05-09 19:45:00+09
 17 | 林 結衣   |     60 | 2026-06-29 10:15:00+09
 18 | 清水 悠斗 | (null) | (null)
 19 | 森 美月   | (null) | (null)
 20 | 池田 誠   | (null) | (null)
(15 rows)
```

- 顧客 18〜20 は注文がないので、注文の列が NULL の行が 1 行ずつ残ります。
- 顧客の条件（`c.id >= 15`）は左のテーブルの条件なので、WHERE に書いてかまいません。

## Q3-2-02 ★

```sql
SELECT c.id, c.name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.id IS NULL;
```

実行結果:

```
 id |   name    
----+-----------
 20 | 池田 誠
 18 | 清水 悠斗
 19 | 森 美月
(3 rows)
```

- LEFT JOIN で相手がない行は、orders の列がすべて NULL になります。orders の主キーの `o.id` が NULL の行を選べば、注文がない顧客だけが残ります。

## Q3-2-03 ★

```sql
SELECT p.id, p.name, p.price
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
WHERE oi.order_id IS NULL;
```

実行結果:

```
 id |           name           | price 
----+--------------------------+-------
 15 | Web カメラ HD            |  4980
 30 | キーボード用パームレスト |  1980
 29 | アルゴリズム図鑑         |  2980
 22 | Web API 設計             |  3500
(4 rows)
```

- order_items の主キーは (order_id, line_no) です。どちらも NOT NULL なので、`oi.order_id IS NULL` で相手がない行を判定できます。

## Q3-2-04 ★

```sql
SELECT c.id, c.name
FROM categories AS c
LEFT JOIN products AS p ON p.category_id = c.id
WHERE p.id IS NULL
ORDER BY c.id;
```

実行結果:

```
 id | name 
----+------
  1 | 家電
  6 | 書籍
  8 | 食品
 10 | 菓子
(4 rows)
```

- 家電・書籍・食品は親のカテゴリで、商品は子のカテゴリに付いています。菓子は、商品がまだ登録されていないカテゴリです。

## Q3-2-05 ★

```sql
SELECT st.name, st.opened_on
FROM stores AS st
LEFT JOIN sales AS s ON s.store = st.name
WHERE s.id IS NULL;
```

実行結果:

```
  name  | opened_on  
--------+------------
 新宿店 | 2026-07-01
(1 row)
```

## Q3-2-06 ★

```sql
SELECT DISTINCT s.store
FROM sales AS s
LEFT JOIN stores AS st ON st.name = s.store
WHERE st.id IS NULL;
```

実行結果:

```
   store    
------------
 オンライン
(1 row)
```

- 相手がない行は 38 行（オンラインの売上）あるので、DISTINCT で店舗名を 1 行にしています。

## Q3-2-07 ★

```sql
SELECT c.name, count(p.id) AS 商品数
FROM categories AS c
LEFT JOIN products AS p ON p.category_id = c.id
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
    name    | 商品数 
------------+--------
 家電       |      0
 PC周辺機器 |      4
 キーボード |      5
 マウス     |      4
 ケーブル   |      4
 書籍       |      0
 技術書     |      7
 食品       |      0
 飲料       |      6
 菓子       |      0
(10 rows)
```

- `count(p.id)` は、相手がない行（p.id が NULL）を数えないので、0 になります（README の 3 節）。

## Q3-2-08 ★

```sql
SELECT c.id, c.name
FROM orders AS o
RIGHT JOIN customers AS c ON c.id = o.customer_id
WHERE o.id IS NULL;
```

実行結果:

```
 id |   name    
----+-----------
 20 | 池田 誠
 18 | 清水 悠斗
 19 | 森 美月
(3 rows)
```

- 残したいテーブル（customers）を右に書き、RIGHT JOIN にしています。結果は Q3-2-02 と同じです。

## Q3-2-09 ★

```sql
SELECT m.month, count(o.id) AS 注文件数
FROM months AS m
LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
GROUP BY m.month
ORDER BY m.month;
```

実行結果:

```
   month    | 注文件数 
------------+----------
 2025-01-01 |        3
 2025-02-01 |        3
 2025-03-01 |        3
 2025-04-01 |        3
 2025-05-01 |        3
 2025-06-01 |        3
 2025-07-01 |        3
 2025-08-01 |        0
 2025-09-01 |        3
 2025-10-01 |        4
 2025-11-01 |        3
 2025-12-01 |        4
 2026-01-01 |        3
 2026-02-01 |        4
 2026-03-01 |        3
 2026-04-01 |        4
 2026-05-01 |        5
 2026-06-01 |        6
(18 rows)
```

- 2025-08 が 0 件で出ています。2-2 の Q2-2-15 では、この月の行は出ませんでした。
- `date_trunc('month', o.ordered_at)` は、セッションのタイムゾーン（Asia/Tokyo）で月の初めに切り詰めます（1-6）。`::date` で date にして、months.month と比べています。

## Q3-2-10 ★

```sql
SELECT p.id, p.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY p.id
ORDER BY p.id;
```

実行結果:

```
 id |              name              | 販売数量 
----+--------------------------------+----------
  1 | メカニカルキーボード K1        |        7
  2 | 静音キーボード S2              |        6
  3 | テンキーレスキーボード T3      |        9
  4 | 薄型キーボード L4              |        6
  5 | ワイヤレスマウス M1            |       12
  6 | ゲーミングマウス G5            |        6
  7 | トラックボール TB              |        5
  8 | 有線マウス W0                  |        3
  9 | USB-C ケーブル 1m              |        5
 10 | USB-C ケーブル 2m              |       11
 11 | HDMI ケーブル 2m               |       10
 12 | Lightning - usb-c 変換ケーブル |        8
 13 | USB ハブ 4ポート               |        7
 14 | モニターアーム                 |        7
 15 | Web カメラ HD                  |        0
 16 | ドッキングステーション         |       10
 17 | SQL 実践入門                   |        6
 18 | PostgreSQL 徹底解説            |        4
 19 | Java 設計パターン              |        8
 20 | snake_case で書く Python       |        5
 21 | Docker 入門 旧版               |        1
 22 | Web API 設計                   |        0
 23 | 果汁100%オレンジジュース       |       21
 24 | 緑茶 500ml                     |       31
 25 | ドリップコーヒー 10袋          |       23
 26 | ミネラルウォーター 2L 6本      |        5
 27 | エナジードリンク 250ml         |       11
 28 | 炭酸水 500ml 24本              |        7
 29 | アルゴリズム図鑑               |        0
 30 | キーボード用パームレスト       |        0
(30 rows)
```

- 売れていない商品は、sum の入力が NULL だけになるので、結果が NULL になります（2-1）。COALESCE で 0 にしています。

## Q3-2-11 ★★

```sql
SELECT c.id, c.name, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 注文件数 
----+-------------+----------
  1 | 山田 太郎   |        6
  2 | 鈴木 花子   |        5
  3 | 佐藤 健     |        3
  4 | 高橋 美咲   |        4
  5 | 田中 一郎   |        2
  6 | 伊藤 さくら |        4
  7 | 渡辺 翔     |        3
  8 | 中村 由美   |        5
  9 | 小林 大輔   |        1
 10 | 加藤 愛     |        4
 11 | 吉田 拓海   |        2
 12 | 山本 真理   |        6
 13 | 松本 蓮     |        2
 14 | 井上 陽菜   |        1
 15 | 佐藤 健     |        2
 16 | 木村 修     |        2
 17 | 林 結衣     |        8
 18 | 清水 悠斗   |        0
 19 | 森 美月     |        0
 20 | 池田 誠     |        0
(20 rows)
```

## Q3-2-12 ★★

```sql
SELECT c.id, c.name, count(*) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 注文件数 
----+-------------+----------
  1 | 山田 太郎   |        6
  2 | 鈴木 花子   |        5
  3 | 佐藤 健     |        3
  4 | 高橋 美咲   |        4
  5 | 田中 一郎   |        2
  6 | 伊藤 さくら |        4
  7 | 渡辺 翔     |        3
  8 | 中村 由美   |        5
  9 | 小林 大輔   |        1
 10 | 加藤 愛     |        4
 11 | 吉田 拓海   |        2
 12 | 山本 真理   |        6
 13 | 松本 蓮     |        2
 14 | 井上 陽菜   |        1
 15 | 佐藤 健     |        2
 16 | 木村 修     |        2
 17 | 林 結衣     |        8
 18 | 清水 悠斗   |        1
 19 | 森 美月     |        1
 20 | 池田 誠     |        1
(20 rows)
```

- 注文のない顧客 18〜20 が、1 件になっています。
- LEFT JOIN は、相手がない顧客も 1 行残します。`count(*)` は行の数を数えるので、その 1 行も数えてしまいます。
- `count(o.id)` なら、NULL の o.id を数えないので 0 になります（Q3-2-11）。

## Q3-2-13 ★★

```sql
SELECT c.id, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id AND o.status <> 'cancelled'
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id | 注文件数 
----+----------
  1 |        5
  2 |        5
  3 |        3
  4 |        4
  5 |        2
  6 |        4
  7 |        3
  8 |        4
  9 |        1
 10 |        3
 11 |        2
 12 |        5
 13 |        2
 14 |        1
 15 |        2
 16 |        0
 17 |        7
 18 |        0
 19 |        0
 20 |        0
(20 rows)
```

WHERE に書いた場合:

```sql
SELECT c.id, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.status <> 'cancelled'
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id | 注文件数 
----+----------
  1 |        5
  2 |        5
  3 |        3
  4 |        4
  5 |        2
  6 |        4
  7 |        3
  8 |        4
  9 |        1
 10 |        3
 11 |        2
 12 |        5
 13 |        2
 14 |        1
 15 |        2
 17 |        7
(16 rows)
```

- WHERE に書くと、顧客 16・18・19・20 が消えて、16 人になっています。
- ON に書いた条件は、結合の前に、相手として結合する行を決めます。WHERE の条件は、結合した後で行を絞ります（公式ドキュメント「Queries」の Joined Tables）。
- 顧客 18〜20 は、LEFT JOIN で残った行の o.status が NULL です。`NULL <> 'cancelled'` は NULL なので、WHERE で消えます（1-3）。
- 顧客 16 は注文 2 件がどちらもキャンセルなので、WHERE で両方の行が消えます。

## Q3-2-14 ★★

```sql
SELECT st.name AS 店舗マスタ, s.store AS 売上の店舗, count(s.id) AS 売上件数
FROM stores AS st
FULL JOIN sales AS s ON s.store = st.name
GROUP BY st.name, s.store
ORDER BY st.name, s.store;
```

実行結果:

```
 店舗マスタ | 売上の店舗 | 売上件数 
------------+------------+----------
 博多店     | 博多店     |       16
 新宿店     | (null)     |        0
 梅田店     | 梅田店     |       31
 渋谷店     | 渋谷店     |       35
 (null)     | オンライン |       38
(5 rows)
```

- 「売上の店舗」が NULL の行（新宿店）: 店舗マスタにはあるが、売上がない店舗です。
- 「店舗マスタ」が NULL の行（オンライン）: 売上はあるが、店舗マスタにない店舗です。
- 両方に値がある行は、内部結合でも出る行です。

## Q3-2-15 ★★

```sql
SELECT st.name, st.prefecture, COALESCE(sum(s.quantity * s.unit_price), 0) AS 売上金額
FROM stores AS st
LEFT JOIN sales AS s ON s.store = st.name
GROUP BY st.id
ORDER BY st.id;
```

実行結果:

```
  name  | prefecture | 売上金額 
--------+------------+----------
 渋谷店 | 東京都     |    36678
 梅田店 | 大阪府     |    37394
 博多店 | 福岡県     |    14950
 新宿店 | 東京都     |        0
(4 rows)
```

## Q3-2-16 ★★

```sql
SELECT c.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM categories AS c
LEFT JOIN products AS p ON p.category_id = c.id
LEFT JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
    name    | 販売数量 
------------+----------
 家電       |        0
 PC周辺機器 |       24
 キーボード |       28
 マウス     |       26
 ケーブル   |       34
 書籍       |        0
 技術書     |       24
 食品       |        0
 飲料       |       98
 菓子       |        0
(10 rows)
```

- 2 つ目の JOIN も LEFT JOIN にしています。INNER JOIN にすると、商品のないカテゴリの行が消えます（README の 7 節）。

## Q3-2-17 ★★

```sql
SELECT c.id, c.name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id AND o.ordered_at >= '2026-01-01'
WHERE o.id IS NULL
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

- 「2026 年の注文」を相手として結合し、相手がない顧客を探しています。日付の条件は ON に書きます。
- 典型的な誤答: `WHERE o.ordered_at >= '2026-01-01' AND o.id IS NULL`。o.id が NULL の行は ordered_at も NULL なので、この条件はどの行でも true になりません。結果は 0 行です。

```sql
SELECT c.id, c.name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.ordered_at >= '2026-01-01' AND o.id IS NULL
ORDER BY c.id;
```

実行結果:

```
 id | name 
----+------
(0 rows)
```

## Q3-2-18 ★★

```sql
SELECT c.id, c.name,
       CASE WHEN max(o.ordered_at) IS NULL THEN '注文なし'
            ELSE max(o.ordered_at)::text
       END AS 最後の注文
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id |    name     |       最後の注文       
----+-------------+------------------------
  1 | 山田 太郎   | 2026-05-02 11:20:00+09
  2 | 鈴木 花子   | 2026-06-01 12:05:00+09
  3 | 佐藤 健     | 2026-04-03 10:25:00+09
  4 | 高橋 美咲   | 2026-05-30 15:00:00+09
  5 | 田中 一郎   | 2026-04-18 21:10:00+09
  6 | 伊藤 さくら | 2026-05-16 07:55:00+09
  7 | 渡辺 翔     | 2026-06-12 09:40:00+09
  8 | 中村 由美   | 2026-06-07 20:10:00+09
  9 | 小林 大輔   | 2026-01-07 14:45:00+09
 10 | 加藤 愛     | 2026-06-23 21:50:00+09
 11 | 吉田 拓海   | 2026-05-23 22:15:00+09
 12 | 山本 真理   | 2026-02-14 20:00:00+09
 13 | 松本 蓮     | 2026-04-11 20:35:00+09
 14 | 井上 陽菜   | 2026-04-27 13:50:00+09
 15 | 佐藤 健     | 2026-06-18 18:30:00+09
 16 | 木村 修     | 2025-11-28 23:40:00+09
 17 | 林 結衣     | 2026-06-29 10:15:00+09
 18 | 清水 悠斗   | 注文なし
 19 | 森 美月     | 注文なし
 20 | 池田 誠     | 注文なし
(20 rows)
```

- CASE の分岐の結果の型をそろえるため、日時を `::text` で文字列にしています（1-7 の 5 節）。
- 別解: `COALESCE(max(o.ordered_at)::text, '注文なし')` でも同じ結果になります。

## Q3-2-19 ★★

```sql
SELECT p.name, count(oi.order_id) AS 販売回数
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY p.id
ORDER BY 販売回数 DESC, p.id;
```

実行結果:

```
              name              | 販売回数 
--------------------------------+----------
 ワイヤレスマウス M1            |       10
 果汁100%オレンジジュース       |       10
 HDMI ケーブル 2m               |        9
 USB-C ケーブル 2m              |        8
 ドッキングステーション         |        8
 メカニカルキーボード K1        |        7
 テンキーレスキーボード T3      |        7
 緑茶 500ml                     |        7
 Lightning - usb-c 変換ケーブル |        6
 USB ハブ 4ポート               |        6
 モニターアーム                 |        6
 ドリップコーヒー 10袋          |        6
 静音キーボード S2              |        5
 薄型キーボード L4              |        5
 SQL 実践入門                   |        5
 Java 設計パターン              |        5
 snake_case で書く Python       |        5
 ミネラルウォーター 2L 6本      |        5
 エナジードリンク 250ml         |        5
 炭酸水 500ml 24本              |        5
 ゲーミングマウス G5            |        4
 トラックボール TB              |        3
 USB-C ケーブル 1m              |        3
 PostgreSQL 徹底解説            |        3
 有線マウス W0                  |        2
 Docker 入門 旧版               |        1
 Web カメラ HD                  |        0
 Web API 設計                   |        0
 アルゴリズム図鑑               |        0
 キーボード用パームレスト       |        0
(30 rows)
```

## Q3-2-20 ★★

```sql
SELECT p.id, p.name, max(o.ordered_at) AS 最後に売れた日時
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
LEFT JOIN orders AS o ON o.id = oi.order_id
GROUP BY p.id
ORDER BY p.id;
```

実行結果:

```
 id |              name              |    最後に売れた日時    
----+--------------------------------+------------------------
  1 | メカニカルキーボード K1        | 2026-01-19 21:15:00+09
  2 | 静音キーボード S2              | 2026-06-23 21:50:00+09
  3 | テンキーレスキーボード T3      | 2026-06-18 18:30:00+09
  4 | 薄型キーボード L4              | 2025-12-12 19:55:00+09
  5 | ワイヤレスマウス M1            | 2026-04-03 10:25:00+09
  6 | ゲーミングマウス G5            | 2026-03-24 19:20:00+09
  7 | トラックボール TB              | 2026-06-29 10:15:00+09
  8 | 有線マウス W0                  | 2025-04-26 11:55:00+09
  9 | USB-C ケーブル 1m              | 2026-04-18 21:10:00+09
 10 | USB-C ケーブル 2m              | 2026-06-07 20:10:00+09
 11 | HDMI ケーブル 2m               | 2026-06-23 21:50:00+09
 12 | Lightning - usb-c 変換ケーブル | 2026-05-30 15:00:00+09
 13 | USB ハブ 4ポート               | 2026-05-23 22:15:00+09
 14 | モニターアーム                 | 2026-02-14 20:00:00+09
 15 | Web カメラ HD                  | (null)
 16 | ドッキングステーション         | 2026-05-16 07:55:00+09
 17 | SQL 実践入門                   | 2025-09-27 20:45:00+09
 18 | PostgreSQL 徹底解説            | 2026-01-07 14:45:00+09
 19 | Java 設計パターン              | 2026-05-09 19:45:00+09
 20 | snake_case で書く Python       | 2026-06-23 21:50:00+09
 21 | Docker 入門 旧版               | 2025-01-08 19:42:00+09
 22 | Web API 設計                   | (null)
 23 | 果汁100%オレンジジュース       | 2026-06-12 09:40:00+09
 24 | 緑茶 500ml                     | 2026-03-12 13:05:00+09
 25 | ドリップコーヒー 10袋          | 2026-06-18 18:30:00+09
 26 | ミネラルウォーター 2L 6本      | 2026-06-12 09:40:00+09
 27 | エナジードリンク 250ml         | 2026-02-27 22:30:00+09
 28 | 炭酸水 500ml 24本              | 2026-06-01 12:05:00+09
 29 | アルゴリズム図鑑               | (null)
 30 | キーボード用パームレスト       | (null)
(30 rows)
```

- 2 つ目の JOIN も LEFT JOIN にしないと、売れていない商品が消えます。

## Q3-2-21 ★★★

```sql
SELECT c.id, o.id AS 注文id, oi.line_no, oi.product_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE c.id >= 16
ORDER BY c.id, o.id, oi.line_no;
```

実行結果:

```
 id | 注文id | line_no | product_id 
----+--------+---------+------------
 16 |     14 |       1 |          5
 16 |     31 |       1 |         11
 17 |      3 |       1 |          1
 17 |      9 |       1 |          1
 17 |      9 |       2 |          8
 17 |      9 |       3 |         26
 17 |     17 |       1 |          1
 17 |     24 |       1 |         17
 17 |     24 |       2 |          2
 17 |     24 |       3 |         13
 17 |     34 |       1 |         23
 17 |     34 |       2 |          6
 17 |     34 |       3 |         27
 17 |     43 |       1 |         16
 17 |     43 |       2 |          9
 17 |     43 |       3 |          6
 17 |     51 |       1 |         10
 17 |     51 |       2 |         13
 17 |     51 |       3 |         19
 17 |     51 |       4 |          3
 17 |     60 |       1 |          7
(21 rows)
```

- LEFT JOIN で残った顧客 18〜20 の行は、o.id が NULL です。その後の INNER JOIN の条件 `oi.order_id = o.id` は NULL になり true にならないので、その行は消えます。
- JOIN は左から順に処理されます（公式ドキュメント「Queries」の Joined Tables）。「(customers LEFT JOIN orders) INNER JOIN order_items」の順に結合されるので、最後の INNER JOIN で相手がない行が消えます。

直した SQL:

```sql
SELECT c.id, o.id AS 注文id, oi.line_no, oi.product_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
LEFT JOIN order_items AS oi ON oi.order_id = o.id
WHERE c.id >= 16
ORDER BY c.id, o.id, oi.line_no;
```

実行結果:

```
 id | 注文id | line_no | product_id 
----+--------+---------+------------
 16 |     14 |       1 |          5
 16 |     31 |       1 |         11
 17 |      3 |       1 |          1
 17 |      9 |       1 |          1
 17 |      9 |       2 |          8
 17 |      9 |       3 |         26
 17 |     17 |       1 |          1
 17 |     24 |       1 |         17
 17 |     24 |       2 |          2
 17 |     24 |       3 |         13
 17 |     34 |       1 |         23
 17 |     34 |       2 |          6
 17 |     34 |       3 |         27
 17 |     43 |       1 |         16
 17 |     43 |       2 |          9
 17 |     43 |       3 |          6
 17 |     51 |       1 |         10
 17 |     51 |       2 |         13
 17 |     51 |       3 |         19
 17 |     51 |       4 |          3
 17 |     60 |       1 |          7
 18 | (null) |  (null) |     (null)
 19 | (null) |  (null) |     (null)
 20 | (null) |  (null) |     (null)
(24 rows)
```

## Q3-2-22 ★★★

```sql
SELECT p.id, p.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM products AS p
LEFT JOIN (order_items AS oi
           JOIN orders AS o ON o.id = oi.order_id AND o.status <> 'cancelled')
       ON oi.product_id = p.id
GROUP BY p.id
ORDER BY p.id;
```

実行結果:

```
 id |              name              | 販売数量 
----+--------------------------------+----------
  1 | メカニカルキーボード K1        |        7
  2 | 静音キーボード S2              |        6
  3 | テンキーレスキーボード T3      |        8
  4 | 薄型キーボード L4              |        4
  5 | ワイヤレスマウス M1            |       11
  6 | ゲーミングマウス G5            |        4
  7 | トラックボール TB              |        3
  8 | 有線マウス W0                  |        3
  9 | USB-C ケーブル 1m              |        5
 10 | USB-C ケーブル 2m              |       11
 11 | HDMI ケーブル 2m               |        9
 12 | Lightning - usb-c 変換ケーブル |        8
 13 | USB ハブ 4ポート               |        7
 14 | モニターアーム                 |        6
 15 | Web カメラ HD                  |        0
 16 | ドッキングステーション         |        8
 17 | SQL 実践入門                   |        6
 18 | PostgreSQL 徹底解説            |        4
 19 | Java 設計パターン              |        6
 20 | snake_case で書く Python       |        4
 21 | Docker 入門 旧版               |        1
 22 | Web API 設計                   |        0
 23 | 果汁100%オレンジジュース       |       18
 24 | 緑茶 500ml                     |       29
 25 | ドリップコーヒー 10袋          |       23
 26 | ミネラルウォーター 2L 6本      |        4
 27 | エナジードリンク 250ml         |       10
 28 | 炭酸水 500ml 24本              |        7
 29 | アルゴリズム図鑑               |        0
 30 | キーボード用パームレスト       |        0
(30 rows)
```

- 括弧の中で、「キャンセル以外の注文の明細」を先に作り（内部結合）、それを products に LEFT JOIN しています。括弧で結合の順序を指定できます（公式ドキュメント「Queries」の Joined Tables）。

別解: 両方を LEFT JOIN にして、キャンセルの条件を集計の側で除く

```sql
SELECT p.id, p.name,
       COALESCE(sum(oi.quantity) FILTER (WHERE o.status <> 'cancelled'), 0) AS 販売数量
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
LEFT JOIN orders AS o ON o.id = oi.order_id
GROUP BY p.id
ORDER BY p.id;
```

実行結果:

```
 id |              name              | 販売数量 
----+--------------------------------+----------
  1 | メカニカルキーボード K1        |        7
  2 | 静音キーボード S2              |        6
  3 | テンキーレスキーボード T3      |        8
  4 | 薄型キーボード L4              |        4
  5 | ワイヤレスマウス M1            |       11
  6 | ゲーミングマウス G5            |        4
  7 | トラックボール TB              |        3
  8 | 有線マウス W0                  |        3
  9 | USB-C ケーブル 1m              |        5
 10 | USB-C ケーブル 2m              |       11
 11 | HDMI ケーブル 2m               |        9
 12 | Lightning - usb-c 変換ケーブル |        8
 13 | USB ハブ 4ポート               |        7
 14 | モニターアーム                 |        6
 15 | Web カメラ HD                  |        0
 16 | ドッキングステーション         |        8
 17 | SQL 実践入門                   |        6
 18 | PostgreSQL 徹底解説            |        4
 19 | Java 設計パターン              |        6
 20 | snake_case で書く Python       |        4
 21 | Docker 入門 旧版               |        1
 22 | Web API 設計                   |        0
 23 | 果汁100%オレンジジュース       |       18
 24 | 緑茶 500ml                     |       29
 25 | ドリップコーヒー 10袋          |       23
 26 | ミネラルウォーター 2L 6本      |        4
 27 | エナジードリンク 250ml         |       10
 28 | 炭酸水 500ml 24本              |        7
 29 | アルゴリズム図鑑               |        0
 30 | キーボード用パームレスト       |        0
(30 rows)
```

- 典型的な誤答: `LEFT JOIN order_items ... LEFT JOIN orders ... WHERE o.status <> 'cancelled'`。WHERE で、売れていない商品の行（o.status が NULL）と、キャンセルの注文でしか売れていない商品の行が消えます。

```sql
SELECT p.id, p.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
LEFT JOIN orders AS o ON o.id = oi.order_id
WHERE o.status <> 'cancelled'
GROUP BY p.id
ORDER BY p.id;
```

実行結果:

```
 id |              name              | 販売数量 
----+--------------------------------+----------
  1 | メカニカルキーボード K1        |        7
  2 | 静音キーボード S2              |        6
  3 | テンキーレスキーボード T3      |        8
  4 | 薄型キーボード L4              |        4
  5 | ワイヤレスマウス M1            |       11
  6 | ゲーミングマウス G5            |        4
  7 | トラックボール TB              |        3
  8 | 有線マウス W0                  |        3
  9 | USB-C ケーブル 1m              |        5
 10 | USB-C ケーブル 2m              |       11
 11 | HDMI ケーブル 2m               |        9
 12 | Lightning - usb-c 変換ケーブル |        8
 13 | USB ハブ 4ポート               |        7
 14 | モニターアーム                 |        6
 16 | ドッキングステーション         |        8
 17 | SQL 実践入門                   |        6
 18 | PostgreSQL 徹底解説            |        4
 19 | Java 設計パターン              |        6
 20 | snake_case で書く Python       |        4
 21 | Docker 入門 旧版               |        1
 23 | 果汁100%オレンジジュース       |       18
 24 | 緑茶 500ml                     |       29
 25 | ドリップコーヒー 10袋          |       23
 26 | ミネラルウォーター 2L 6本      |        4
 27 | エナジードリンク 250ml         |       10
 28 | 炭酸水 500ml 24本              |        7
(26 rows)
```

- 解答は 30 行ですが、誤答は 26 行で、売れていない商品 15・22・29・30 が消えています。
- 今のデータには、キャンセルの注文でしか売れていない商品はありません。そうした商品があれば、誤答ではその商品も消えます（WHERE で、その商品の行がすべて除かれるため）。

## Q3-2-23 ★★★

```sql
SELECT m.month,
       count(DISTINCT o.id) AS 注文件数,
       COALESCE(sum(oi.quantity * oi.unit_price), 0) AS 合計金額
FROM months AS m
LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
LEFT JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY m.month
ORDER BY m.month;
```

実行結果:

```
   month    | 注文件数 | 合計金額 
------------+----------+----------
 2025-01-01 |        3 |    57340
 2025-02-01 |        3 |    38420
 2025-03-01 |        3 |    62060
 2025-04-01 |        3 |    48520
 2025-05-01 |        3 |    29660
 2025-06-01 |        3 |    33440
 2025-07-01 |        3 |    39960
 2025-08-01 |        0 |        0
 2025-09-01 |        3 |    76220
 2025-10-01 |        4 |    54200
 2025-11-01 |        3 |    70120
 2025-12-01 |        4 |    98780
 2026-01-01 |        3 |    94540
 2026-02-01 |        4 |    57400
 2026-03-01 |        3 |    48360
 2026-04-01 |        4 |    36320
 2026-05-01 |        5 |   107840
 2026-06-01 |        6 |    72040
(18 rows)
```

- orders と order_items を結合すると、注文 1 件が明細の数だけの行になります。注文件数を `count(o.id)` で数えると明細の行数になってしまうので、`count(DISTINCT o.id)` にしています（3-1 の Q3-1-21）。
- `count(DISTINCT o.id)` も NULL を数えないので、注文のない月は 0 になります。

## Q3-2-24 ★★★

```sql
SELECT c.id, c.name,
       count(o.id) AS 注文件数,
       count(o.id) FILTER (WHERE o.status = 'cancelled') AS キャンセル件数,
       CASE WHEN count(o.id) = 0 THEN '注文なし'
            WHEN count(o.id) = count(o.id) FILTER (WHERE o.status = 'cancelled') THEN 'キャンセルのみ'
            ELSE '購入あり'
       END AS 区分
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 注文件数 | キャンセル件数 |      区分      
----+-------------+----------+----------------+----------------
  1 | 山田 太郎   |        6 |              1 | 購入あり
  2 | 鈴木 花子   |        5 |              0 | 購入あり
  3 | 佐藤 健     |        3 |              0 | 購入あり
  4 | 高橋 美咲   |        4 |              0 | 購入あり
  5 | 田中 一郎   |        2 |              0 | 購入あり
  6 | 伊藤 さくら |        4 |              0 | 購入あり
  7 | 渡辺 翔     |        3 |              0 | 購入あり
  8 | 中村 由美   |        5 |              1 | 購入あり
  9 | 小林 大輔   |        1 |              0 | 購入あり
 10 | 加藤 愛     |        4 |              1 | 購入あり
 11 | 吉田 拓海   |        2 |              0 | 購入あり
 12 | 山本 真理   |        6 |              1 | 購入あり
 13 | 松本 蓮     |        2 |              0 | 購入あり
 14 | 井上 陽菜   |        1 |              0 | 購入あり
 15 | 佐藤 健     |        2 |              0 | 購入あり
 16 | 木村 修     |        2 |              2 | キャンセルのみ
 17 | 林 結衣     |        8 |              1 | 購入あり
 18 | 清水 悠斗   |        0 |              0 | 注文なし
 19 | 森 美月     |        0 |              0 | 注文なし
 20 | 池田 誠     |        0 |              0 | 注文なし
(20 rows)
```

- CASE の中にも集約関数を書けます。CASE は SELECT の式なので、集約の後に計算されます（2-4）。
- WHEN は上から順に評価されます。「注文なし」を先に判定しないと、注文 0 件の顧客は `0 = 0` で「キャンセルのみ」になってしまいます（1-7 の 4 節）。

## Q3-2-25 ★★★

```sql
SELECT DISTINCT COALESCE(st.name, s.store) AS 店舗名,
       CASE WHEN s.id IS NULL THEN '店舗マスタだけ' ELSE '売上だけ' END AS ある場所
FROM stores AS st
FULL JOIN sales AS s ON s.store = st.name
WHERE st.id IS NULL OR s.id IS NULL;
```

実行結果:

```
   店舗名   |    ある場所    
------------+----------------
 オンライン | 売上だけ
 新宿店     | 店舗マスタだけ
(2 rows)
```

- FULL JOIN で、どちらかの側が NULL の行が「片方にしかない」行です。
- 店舗名は、どちらの側が NULL かによって、st.name か s.store の片方にしか入っていないので、COALESCE で 1 つの列にまとめています。
- オンラインの売上は 38 行あるので、DISTINCT で 1 行にしています。
