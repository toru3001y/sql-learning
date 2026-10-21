# 1-2 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。ORDER BY を付けていないので、行の順序は環境によって変わることがあります。

## Q1-2-01 ★

```sql
SELECT id, name, prefecture FROM customers WHERE prefecture = '東京都';
```

実行結果:

```
 id |    name     | prefecture 
----+-------------+------------
  1 | 山田 太郎   | 東京都
  2 | 鈴木 花子   | 東京都
  6 | 伊藤 さくら | 東京都
 12 | 山本 真理   | 東京都
 15 | 佐藤 健     | 東京都
 18 | 清水 悠斗   | 東京都
(6 rows)
```

**解説**

- 文字列の値はシングルクォートで囲みます。
- `=` は完全に一致する行だけを選びます。`'東京'` と書くと、`'東京都'` の行は選ばれません。

## Q1-2-02 ★

```sql
SELECT id, name, price FROM products WHERE price >= 10000;
```

実行結果:

```
 id |           name            | price 
----+---------------------------+-------
  1 | メカニカルキーボード K1   | 24800
  3 | テンキーレスキーボード T3 | 12800
 14 | モニターアーム            | 19800
 16 | ドッキングステーション    | 15800
(4 rows)
```

**解説**

- 「以上」は `>=`、「より大きい」は `>` です。`> 10000` と書くと、ちょうど 10,000 円の商品が含まれなくなります（このデータには、ちょうど 10,000 円の商品はありません）。
- 数値の定数はクォートで囲みません。

## Q1-2-03 ★

```sql
SELECT id, customer_id, status, ordered_at FROM orders WHERE status = 'cancelled';
```

実行結果:

```
 id | customer_id |  status   |       ordered_at       
----+-------------+-----------+------------------------
  6 |           8 | cancelled | 2025-02-24 13:30:00+09
 14 |          16 | cancelled | 2025-05-19 20:30:00+09
 20 |           1 | cancelled | 2025-07-15 22:05:00+09
 31 |          16 | cancelled | 2025-11-28 23:40:00+09
 32 |          12 | cancelled | 2025-12-03 12:20:00+09
 34 |          17 | cancelled | 2025-12-20 10:30:00+09
 45 |          10 | cancelled | 2026-03-24 19:20:00+09
(7 rows)
```

## Q1-2-04 ★

```sql
SELECT id, name, price FROM products WHERE price BETWEEN 1000 AND 5000;
```

実行結果:

```
 id |              name              | price 
----+--------------------------------+-------
  4 | 薄型キーボード L4              |  5000
  5 | ワイヤレスマウス M1            |  3980
  8 | 有線マウス W0                  |  1000
  9 | USB-C ケーブル 1m              |  1280
 10 | USB-C ケーブル 2m              |  1580
 11 | HDMI ケーブル 2m               |  1480
 12 | Lightning - usb-c 変換ケーブル |  1980
 13 | USB ハブ 4ポート               |  2480
 15 | Web カメラ HD                  |  4980
 17 | SQL 実践入門                   |  3200
 18 | PostgreSQL 徹底解説            |  4800
 19 | Java 設計パターン              |  3800
 20 | snake_case で書く Python       |  2800
 21 | Docker 入門 旧版               |  2600
 22 | Web API 設計                   |  3500
 26 | ミネラルウォーター 2L 6本      |  1080
 28 | 炭酸水 500ml 24本              |  2380
 29 | アルゴリズム図鑑               |  2980
 30 | キーボード用パームレスト       |  1980
(19 rows)
```

**解説**

- ちょうど 1,000 円の有線マウス W0（id 8）と、ちょうど 5,000 円の薄型キーボード L4（id 4）が含まれています。BETWEEN は両端を含み、`price >= 1000 AND price <= 5000` と同じ意味です。

**別解**

```sql
SELECT id, name, price FROM products WHERE price >= 1000 AND price <= 5000;
```

実行結果:

```
 id |              name              | price 
----+--------------------------------+-------
  4 | 薄型キーボード L4              |  5000
  5 | ワイヤレスマウス M1            |  3980
  8 | 有線マウス W0                  |  1000
  9 | USB-C ケーブル 1m              |  1280
 10 | USB-C ケーブル 2m              |  1580
 11 | HDMI ケーブル 2m               |  1480
 12 | Lightning - usb-c 変換ケーブル |  1980
 13 | USB ハブ 4ポート               |  2480
 15 | Web カメラ HD                  |  4980
 17 | SQL 実践入門                   |  3200
 18 | PostgreSQL 徹底解説            |  4800
 19 | Java 設計パターン              |  3800
 20 | snake_case で書く Python       |  2800
 21 | Docker 入門 旧版               |  2600
 22 | Web API 設計                   |  3500
 26 | ミネラルウォーター 2L 6本      |  1080
 28 | 炭酸水 500ml 24本              |  2380
 29 | アルゴリズム図鑑               |  2980
 30 | キーボード用パームレスト       |  1980
(19 rows)
```

## Q1-2-05 ★

```sql
SELECT id, name, prefecture FROM customers WHERE prefecture IN ('東京都', '大阪府');
```

実行結果:

```
 id |    name     | prefecture 
----+-------------+------------
  1 | 山田 太郎   | 東京都
  2 | 鈴木 花子   | 東京都
  3 | 佐藤 健     | 大阪府
  6 | 伊藤 さくら | 東京都
  8 | 中村 由美   | 大阪府
 10 | 加藤 愛     | 大阪府
 12 | 山本 真理   | 東京都
 15 | 佐藤 健     | 東京都
 17 | 林 結衣     | 大阪府
 18 | 清水 悠斗   | 東京都
(10 rows)
```

**別解**

```sql
SELECT id, name, prefecture FROM customers WHERE prefecture = '東京都' OR prefecture = '大阪府';
```

実行結果:

```
 id |    name     | prefecture 
----+-------------+------------
  1 | 山田 太郎   | 東京都
  2 | 鈴木 花子   | 東京都
  3 | 佐藤 健     | 大阪府
  6 | 伊藤 さくら | 東京都
  8 | 中村 由美   | 大阪府
 10 | 加藤 愛     | 大阪府
 12 | 山本 真理   | 東京都
 15 | 佐藤 健     | 東京都
 17 | 林 結衣     | 大阪府
 18 | 清水 悠斗   | 東京都
(10 rows)
```

**解説**

- IN は、`=` を OR でつないだものの短縮形です。値が増えても、IN のほうが短く読みやすく書けます。

## Q1-2-06 ★

```sql
SELECT id, name FROM products WHERE name LIKE 'USB%';
```

実行結果:

```
 id |       name        
----+-------------------
  9 | USB-C ケーブル 1m
 10 | USB-C ケーブル 2m
 13 | USB ハブ 4ポート
(3 rows)
```

**解説**

- `'USB%'` は「USB で始まり、その後に 0 文字以上の任意の文字列が続く」という意味です。
- `Lightning - usb-c 変換ケーブル`（id 12）は、`USB` で始まっていないうえに小文字なので、含まれません。

## Q1-2-07 ★★

```sql
SELECT id, status FROM orders WHERE status <> 'delivered';
```

実行結果:

```
 id |  status   
----+-----------
  6 | cancelled
 14 | cancelled
 20 | cancelled
 31 | cancelled
 32 | cancelled
 34 | cancelled
 45 | cancelled
 48 | shipped
 49 | shipped
 50 | shipped
 51 | shipped
 52 | shipped
 53 | shipped
 54 | pending
 55 | pending
 56 | pending
 57 | pending
 58 | pending
 59 | pending
 60 | pending
(20 rows)
```

**解説**

- 20 件です（全 60 件のうち、delivered の 40 件以外）。
- `!=` でも同じ結果になります。公式ドキュメントでは、`<>` が標準 SQL の書き方で、`!=` はその別名とされています。

**別解**

```sql
SELECT id, status FROM orders WHERE NOT status = 'delivered';
```

実行結果:

```
 id |  status   
----+-----------
  6 | cancelled
 14 | cancelled
 20 | cancelled
 31 | cancelled
 32 | cancelled
 34 | cancelled
 45 | cancelled
 48 | shipped
 49 | shipped
 50 | shipped
 51 | shipped
 52 | shipped
 53 | shipped
 54 | pending
 55 | pending
 56 | pending
 57 | pending
 58 | pending
 59 | pending
 60 | pending
(20 rows)
```

## Q1-2-08 ★★

括弧なし:

```sql
SELECT id, name, prefecture, birth_date FROM customers
WHERE prefecture = '東京都' OR prefecture = '大阪府' AND birth_date >= '1990-01-01';
```

実行結果:

```
 id |    name     | prefecture | birth_date 
----+-------------+------------+------------
  1 | 山田 太郎   | 東京都     | 1985-04-12
  2 | 鈴木 花子   | 東京都     | 1992-08-03
  6 | 伊藤 さくら | 東京都     | 1988-06-30
 10 | 加藤 愛     | 大阪府     | 1997-03-08
 12 | 山本 真理   | 東京都     | 1975-07-22
 15 | 佐藤 健     | 東京都     | 1999-10-04
 17 | 林 結衣     | 大阪府     | 1994-04-01
 18 | 清水 悠斗   | 東京都     | (null)
(8 rows)
```

括弧あり:

```sql
SELECT id, name, prefecture, birth_date FROM customers
WHERE (prefecture = '東京都' OR prefecture = '大阪府') AND birth_date >= '1990-01-01';
```

実行結果:

```
 id |   name    | prefecture | birth_date 
----+-----------+------------+------------
  2 | 鈴木 花子 | 東京都     | 1992-08-03
 10 | 加藤 愛   | 大阪府     | 1997-03-08
 15 | 佐藤 健   | 東京都     | 1999-10-04
 17 | 林 結衣   | 大阪府     | 1994-04-01
(4 rows)
```

**解説**

- 意図どおりなのは、括弧ありのほう（4 件）です。
- AND は OR より優先順位が高いので、括弧なしの条件は次のように解釈されます。

  ```sql
  prefecture = '東京都' OR (prefecture = '大阪府' AND birth_date >= '1990-01-01')
  ```

  つまり「東京都の顧客全員」と「大阪府で 1990 年以降生まれの顧客」を合わせた 8 件になります。東京都の 1985 年生まれ（id 1）や、誕生日が未登録（id 18）の顧客まで含まれています。
- 括弧ありの結果には、誕生日が未登録（NULL）の東京都の顧客（id 18）は含まれません。`birth_date >= '1990-01-01'` が NULL の行では、真にならないためです（1-3 で扱います）。

## Q1-2-09 ★★

```sql
SELECT id, name FROM products WHERE name LIKE '%usb%';
```

実行結果:

```
 id |              name              
----+--------------------------------
 12 | Lightning - usb-c 変換ケーブル
(1 row)
```

```sql
SELECT id, name FROM products WHERE name ILIKE '%usb%';
```

実行結果:

```
 id |              name              
----+--------------------------------
  9 | USB-C ケーブル 1m
 10 | USB-C ケーブル 2m
 12 | Lightning - usb-c 変換ケーブル
 13 | USB ハブ 4ポート
(4 rows)
```

**解説**

- LIKE は大文字と小文字を区別するので、小文字の `usb` を含む 1 件だけが一致します。
- ILIKE は区別しないので、`USB` を含む商品も一致して 4 件になります。
- ILIKE は PostgreSQL 拡張です（標準 SQL にはない）。ほかのデータベースでも動く書き方については、1-6 の `lower()` を参照してください。

## Q1-2-10 ★★

1\. NOT IN

```sql
SELECT id, name, prefecture FROM customers WHERE prefecture NOT IN ('東京都', '大阪府', '神奈川県');
```

実行結果:

```
 id |   name    | prefecture 
----+-----------+------------
  5 | 田中 一郎 | 愛知県
  7 | 渡辺 翔   | 福岡県
  9 | 小林 大輔 | 北海道
 13 | 松本 蓮   | 愛知県
 14 | 井上 陽菜 | 京都府
 16 | 木村 修   | 福岡県
 20 | 池田 誠   | 沖縄県
(7 rows)
```

2\. NOT BETWEEN

```sql
SELECT id, name, price FROM products WHERE price NOT BETWEEN 1000 AND 5000;
```

実行結果:

```
 id |           name            | price 
----+---------------------------+-------
  1 | メカニカルキーボード K1   | 24800
  2 | 静音キーボード S2         |  9800
  3 | テンキーレスキーボード T3 | 12800
  6 | ゲーミングマウス G5       |  9800
  7 | トラックボール TB         |  7980
 14 | モニターアーム            | 19800
 16 | ドッキングステーション    | 15800
 23 | 果汁100%オレンジジュース  |   180
 24 | 緑茶 500ml                |   150
 25 | ドリップコーヒー 10袋     |   980
 27 | エナジードリンク 250ml    |   220
(11 rows)
```

**解説**

- 1 は、`prefecture <> '東京都' AND prefecture <> '大阪府' AND prefecture <> '神奈川県'` と同じ意味です。
- 2 は、`price < 1000 OR price > 5000` と同じ意味です。ちょうど 1,000 円と 5,000 円の商品は、BETWEEN の範囲に入るので含まれません。
- NOT IN のリストに NULL が入ると、1 件も返らなくなります。これは 1-3 と 3-5 で扱います。

## Q1-2-11 ★★

```sql
SELECT id, ordered_at FROM orders WHERE ordered_at >= '2025-10-01' AND ordered_at < '2025-11-01';
```

実行結果:

```
 id |       ordered_at       
----+------------------------
 25 | 2025-10-01 00:15:00+09
 26 | 2025-10-10 13:40:00+09
 27 | 2025-10-21 21:25:00+09
 28 | 2025-10-30 09:10:00+09
(4 rows)
```

**解説**

- 「10 月 1 日 0 時以上、11 月 1 日 0 時未満」と書くと、10 月中のどの時刻の注文も取りこぼしません。
- タイムゾーンを書いていない `'2025-10-01'` は、セッションのタイムゾーン（Asia/Tokyo）の 10 月 1 日 0 時として解釈されます。そのため、日本時間の 10 月 1 日 0 時 15 分に受けた注文（id 25）が含まれます。

**よくある誤り**: `BETWEEN '2025-10-01' AND '2025-10-31'`

このデータには 10 月 31 日の注文がないので、結果は同じになります。しかし、この書き方では 31 日の 0 時より後の注文を取りこぼします。

```sql
SELECT '2025-10-31 12:00'::timestamptz BETWEEN '2025-10-01' AND '2025-10-31' AS 範囲に入るか;
```

実行結果:

```
 範囲に入るか 
--------------
 f
(1 row)
```

`'2025-10-31'` は 10 月 31 日の 0 時 0 分なので、同じ日の 12 時はその後になり、範囲の外です（`::timestamptz` は型の変換で、1-5 で扱います）。

## Q1-2-12 ★★★

```sql
SELECT id, name FROM products WHERE name LIKE '%\%%';
```

実行結果:

```
 id |           name           
----+--------------------------
 23 | 果汁100%オレンジジュース
(1 row)
```

**解説**

- パターン `'%\%%'` は、前から「任意の文字列」「`%` という文字そのもの」「任意の文字列」という意味です。
- `\%` の `\` がエスケープ文字で、直後の `%` を特別な意味のない普通の文字として扱わせます。

**別解**: エスケープ文字を ESCAPE 句で指定する

```sql
SELECT id, name FROM products WHERE name LIKE '%#%%' ESCAPE '#';
```

実行結果:

```
 id |           name           
----+--------------------------
 23 | 果汁100%オレンジジュース
(1 row)
```

## Q1-2-13 ★★★

1\. エスケープしない場合

```sql
SELECT id, name FROM products WHERE name LIKE '%_%';
```

実行結果:

```
 id |              name              
----+--------------------------------
  1 | メカニカルキーボード K1
  2 | 静音キーボード S2
  3 | テンキーレスキーボード T3
  4 | 薄型キーボード L4
  5 | ワイヤレスマウス M1
  6 | ゲーミングマウス G5
  7 | トラックボール TB
  8 | 有線マウス W0
  9 | USB-C ケーブル 1m
 10 | USB-C ケーブル 2m
 11 | HDMI ケーブル 2m
 12 | Lightning - usb-c 変換ケーブル
 13 | USB ハブ 4ポート
 14 | モニターアーム
 15 | Web カメラ HD
 16 | ドッキングステーション
 17 | SQL 実践入門
 18 | PostgreSQL 徹底解説
 19 | Java 設計パターン
 20 | snake_case で書く Python
 21 | Docker 入門 旧版
 22 | Web API 設計
 23 | 果汁100%オレンジジュース
 24 | 緑茶 500ml
 25 | ドリップコーヒー 10袋
 26 | ミネラルウォーター 2L 6本
 27 | エナジードリンク 250ml
 28 | 炭酸水 500ml 24本
 29 | アルゴリズム図鑑
 30 | キーボード用パームレスト
(30 rows)
```

30 件、つまり全件に一致します。エスケープしない `_` は「任意の 1 文字」なので、`'%_%'` は「1 文字以上の文字列」という意味になるからです。

2\. 正しい SQL

```sql
SELECT id, name FROM products WHERE name LIKE '%\_%';
```

実行結果:

```
 id |           name           
----+--------------------------
 20 | snake_case で書く Python
(1 row)
```

**解説**

- 列名やメールアドレスなどには `_` がよく使われます。`_` を含むかどうかを検索するときは、エスケープを忘れないようにしてください。
