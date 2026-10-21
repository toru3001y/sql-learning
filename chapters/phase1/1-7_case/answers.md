# 1-7 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。

## Q1-7-01 ★

```sql
SELECT name, price,
       CASE WHEN price >= 5000 THEN '高'
            WHEN price >= 1000 THEN '中'
            ELSE '低'
       END AS 価格帯
FROM products;
```

実行結果:

```
              name              | price | 価格帯 
--------------------------------+-------+--------
 メカニカルキーボード K1        | 24800 | 高
 静音キーボード S2              |  9800 | 高
 テンキーレスキーボード T3      | 12800 | 高
 薄型キーボード L4              |  5000 | 高
 ワイヤレスマウス M1            |  3980 | 中
 ゲーミングマウス G5            |  9800 | 高
 トラックボール TB              |  7980 | 高
 有線マウス W0                  |  1000 | 中
 USB-C ケーブル 1m              |  1280 | 中
 USB-C ケーブル 2m              |  1580 | 中
 HDMI ケーブル 2m               |  1480 | 中
 Lightning - usb-c 変換ケーブル |  1980 | 中
 USB ハブ 4ポート               |  2480 | 中
 モニターアーム                 | 19800 | 高
 Web カメラ HD                  |  4980 | 中
 ドッキングステーション         | 15800 | 高
 SQL 実践入門                   |  3200 | 中
 PostgreSQL 徹底解説            |  4800 | 中
 Java 設計パターン              |  3800 | 中
 snake_case で書く Python       |  2800 | 中
 Docker 入門 旧版               |  2600 | 中
 Web API 設計                   |  3500 | 中
 果汁100%オレンジジュース       |   180 | 低
 緑茶 500ml                     |   150 | 低
 ドリップコーヒー 10袋          |   980 | 低
 ミネラルウォーター 2L 6本      |  1080 | 中
 エナジードリンク 250ml         |   220 | 低
 炭酸水 500ml 24本              |  2380 | 中
 アルゴリズム図鑑               |  2980 | 中
 キーボード用パームレスト       |  1980 | 中
(30 rows)
```

**解説**

- 上から順に評価されるので、2 つ目の WHEN に来るのは「5,000 円未満」の商品だけです。そのため、2 つ目の条件は `price >= 1000` だけで「1,000 円以上 5,000 円未満」を表せます。
- ちょうど 5,000 円の薄型キーボード L4 は「高」、ちょうど 1,000 円の有線マウス W0 は「中」です。境界の値がどちらに入るかを、要件と照らし合わせて確認してください。

**別解**: 範囲を明示する

```sql
SELECT name, price,
       CASE WHEN price >= 5000 THEN '高'
            WHEN price BETWEEN 1000 AND 4999 THEN '中'
            ELSE '低'
       END AS 価格帯
FROM products;
```

実行結果:

```
              name              | price | 価格帯 
--------------------------------+-------+--------
 メカニカルキーボード K1        | 24800 | 高
 静音キーボード S2              |  9800 | 高
 テンキーレスキーボード T3      | 12800 | 高
 薄型キーボード L4              |  5000 | 高
 ワイヤレスマウス M1            |  3980 | 中
 ゲーミングマウス G5            |  9800 | 高
 トラックボール TB              |  7980 | 高
 有線マウス W0                  |  1000 | 中
 USB-C ケーブル 1m              |  1280 | 中
 USB-C ケーブル 2m              |  1580 | 中
 HDMI ケーブル 2m               |  1480 | 中
 Lightning - usb-c 変換ケーブル |  1980 | 中
 USB ハブ 4ポート               |  2480 | 中
 モニターアーム                 | 19800 | 高
 Web カメラ HD                  |  4980 | 中
 ドッキングステーション         | 15800 | 高
 SQL 実践入門                   |  3200 | 中
 PostgreSQL 徹底解説            |  4800 | 中
 Java 設計パターン              |  3800 | 中
 snake_case で書く Python       |  2800 | 中
 Docker 入門 旧版               |  2600 | 中
 Web API 設計                   |  3500 | 中
 果汁100%オレンジジュース       |   180 | 低
 緑茶 500ml                     |   150 | 低
 ドリップコーヒー 10袋          |   980 | 低
 ミネラルウォーター 2L 6本      |  1080 | 中
 エナジードリンク 250ml         |   220 | 低
 炭酸水 500ml 24本              |  2380 | 中
 アルゴリズム図鑑               |  2980 | 中
 キーボード用パームレスト       |  1980 | 中
(30 rows)
```

範囲を明示すると、WHEN の順序を入れ替えても結果が変わりません。ただし、価格が整数であることを前提に `4999` と書いています。numeric のように小数がある値では `>= 1000 AND < 5000` と書く必要があり、条件が長くなります。

## Q1-7-02 ★

```sql
SELECT id, status,
       CASE status WHEN 'pending' THEN '受付'
                   WHEN 'shipped' THEN '出荷済み'
                   WHEN 'delivered' THEN '配達完了'
                   WHEN 'cancelled' THEN 'キャンセル'
       END AS 状態
FROM orders;
```

実行結果:

```
 id |  status   |    状態    
----+-----------+------------
  1 | delivered | 配達完了
  2 | delivered | 配達完了
  3 | delivered | 配達完了
  4 | delivered | 配達完了
  5 | delivered | 配達完了
  6 | cancelled | キャンセル
  7 | delivered | 配達完了
  8 | delivered | 配達完了
  9 | delivered | 配達完了
 10 | delivered | 配達完了
 11 | delivered | 配達完了
 12 | delivered | 配達完了
 13 | delivered | 配達完了
 14 | cancelled | キャンセル
 15 | delivered | 配達完了
 16 | delivered | 配達完了
 17 | delivered | 配達完了
 18 | delivered | 配達完了
 19 | delivered | 配達完了
 20 | cancelled | キャンセル
 21 | delivered | 配達完了
 22 | delivered | 配達完了
 23 | delivered | 配達完了
 24 | delivered | 配達完了
 25 | delivered | 配達完了
 26 | delivered | 配達完了
 27 | delivered | 配達完了
 28 | delivered | 配達完了
 29 | delivered | 配達完了
 30 | delivered | 配達完了
 31 | cancelled | キャンセル
 32 | cancelled | キャンセル
 33 | delivered | 配達完了
 34 | cancelled | キャンセル
 35 | delivered | 配達完了
 36 | delivered | 配達完了
 37 | delivered | 配達完了
 38 | delivered | 配達完了
 39 | delivered | 配達完了
 40 | delivered | 配達完了
 41 | delivered | 配達完了
 42 | delivered | 配達完了
 43 | delivered | 配達完了
 44 | delivered | 配達完了
 45 | cancelled | キャンセル
 46 | delivered | 配達完了
 47 | delivered | 配達完了
 48 | shipped   | 出荷済み
 49 | shipped   | 出荷済み
 50 | shipped   | 出荷済み
 51 | shipped   | 出荷済み
 52 | shipped   | 出荷済み
 53 | shipped   | 出荷済み
 54 | pending   | 受付
 55 | pending   | 受付
 56 | pending   | 受付
 57 | pending   | 受付
 58 | pending   | 受付
 59 | pending   | 受付
 60 | pending   | 受付
(60 rows)
```

**解説**

- 1 つの列の値ごとに結果を変えるときは、単純 CASE が簡潔です。
- status の値は、CHECK 制約（0-3 の `\d orders`）で 4 つに限られているので、ELSE を書かなくても NULL になる行はありません。
- ただし、将来ステータスが増えたときに NULL として表示されるのを避けたいなら、`ELSE status`（元の値をそのまま出す）などを書いておく方法もあります。

## Q1-7-03 ★

```sql
SELECT name, stock, CASE WHEN stock = 0 THEN '在庫切れ' ELSE '在庫あり' END AS 在庫状況 FROM products;
```

実行結果:

```
              name              | stock | 在庫状況 
--------------------------------+-------+----------
 メカニカルキーボード K1        |    12 | 在庫あり
 静音キーボード S2              |    30 | 在庫あり
 テンキーレスキーボード T3      |     0 | 在庫切れ
 薄型キーボード L4              |    25 | 在庫あり
 ワイヤレスマウス M1            |    50 | 在庫あり
 ゲーミングマウス G5            |     8 | 在庫あり
 トラックボール TB              |     5 | 在庫あり
 有線マウス W0                  |   100 | 在庫あり
 USB-C ケーブル 1m              |   200 | 在庫あり
 USB-C ケーブル 2m              |   150 | 在庫あり
 HDMI ケーブル 2m               |     0 | 在庫切れ
 Lightning - usb-c 変換ケーブル |    40 | 在庫あり
 USB ハブ 4ポート               |    60 | 在庫あり
 モニターアーム                 |     4 | 在庫あり
 Web カメラ HD                  |     0 | 在庫切れ
 ドッキングステーション         |     6 | 在庫あり
 SQL 実践入門                   |    20 | 在庫あり
 PostgreSQL 徹底解説            |    15 | 在庫あり
 Java 設計パターン              |    10 | 在庫あり
 snake_case で書く Python       |     7 | 在庫あり
 Docker 入門 旧版               |     3 | 在庫あり
 Web API 設計                   |    12 | 在庫あり
 果汁100%オレンジジュース       |   300 | 在庫あり
 緑茶 500ml                     |   500 | 在庫あり
 ドリップコーヒー 10袋          |    80 | 在庫あり
 ミネラルウォーター 2L 6本      |    40 | 在庫あり
 エナジードリンク 250ml         |   120 | 在庫あり
 炭酸水 500ml 24本              |    35 | 在庫あり
 アルゴリズム図鑑               |     9 | 在庫あり
 キーボード用パームレスト       |    35 | 在庫あり
(30 rows)
```

**別解**: 単純 CASE

```sql
SELECT name, stock, CASE stock WHEN 0 THEN '在庫切れ' ELSE '在庫あり' END AS 在庫状況 FROM products;
```

実行結果:

```
              name              | stock | 在庫状況 
--------------------------------+-------+----------
 メカニカルキーボード K1        |    12 | 在庫あり
 静音キーボード S2              |    30 | 在庫あり
 テンキーレスキーボード T3      |     0 | 在庫切れ
 薄型キーボード L4              |    25 | 在庫あり
 ワイヤレスマウス M1            |    50 | 在庫あり
 ゲーミングマウス G5            |     8 | 在庫あり
 トラックボール TB              |     5 | 在庫あり
 有線マウス W0                  |   100 | 在庫あり
 USB-C ケーブル 1m              |   200 | 在庫あり
 USB-C ケーブル 2m              |   150 | 在庫あり
 HDMI ケーブル 2m               |     0 | 在庫切れ
 Lightning - usb-c 変換ケーブル |    40 | 在庫あり
 USB ハブ 4ポート               |    60 | 在庫あり
 モニターアーム                 |     4 | 在庫あり
 Web カメラ HD                  |     0 | 在庫切れ
 ドッキングステーション         |     6 | 在庫あり
 SQL 実践入門                   |    20 | 在庫あり
 PostgreSQL 徹底解説            |    15 | 在庫あり
 Java 設計パターン              |    10 | 在庫あり
 snake_case で書く Python       |     7 | 在庫あり
 Docker 入門 旧版               |     3 | 在庫あり
 Web API 設計                   |    12 | 在庫あり
 果汁100%オレンジジュース       |   300 | 在庫あり
 緑茶 500ml                     |   500 | 在庫あり
 ドリップコーヒー 10袋          |    80 | 在庫あり
 ミネラルウォーター 2L 6本      |    40 | 在庫あり
 エナジードリンク 250ml         |   120 | 在庫あり
 炭酸水 500ml 24本              |    35 | 在庫あり
 アルゴリズム図鑑               |     9 | 在庫あり
 キーボード用パームレスト       |    35 | 在庫あり
(30 rows)
```

## Q1-7-04 ★

```sql
SELECT name, CASE WHEN birth_date IS NULL THEN '未登録' ELSE '登録済み' END AS 誕生日 FROM customers;
```

実行結果:

```
    name     |  誕生日  
-------------+----------
 山田 太郎   | 登録済み
 鈴木 花子   | 登録済み
 佐藤 健     | 登録済み
 高橋 美咲   | 登録済み
 田中 一郎   | 未登録
 伊藤 さくら | 登録済み
 渡辺 翔     | 登録済み
 中村 由美   | 登録済み
 小林 大輔   | 未登録
 加藤 愛     | 登録済み
 吉田 拓海   | 登録済み
 山本 真理   | 登録済み
 松本 蓮     | 登録済み
 井上 陽菜   | 未登録
 佐藤 健     | 登録済み
 木村 修     | 登録済み
 林 結衣     | 登録済み
 清水 悠斗   | 未登録
 森 美月     | 登録済み
 池田 誠     | 登録済み
(20 rows)
```

**解説**

- NULL の判定は、検索 CASE で `IS NULL` を使います。単純 CASE では判定できません（Q1-7-08）。

## Q1-7-05 ★

```sql
SELECT name, CASE WHEN discontinued_at IS NULL THEN '販売中' ELSE '販売終了' END AS 販売状態 FROM products;
```

実行結果:

```
              name              | 販売状態 
--------------------------------+----------
 メカニカルキーボード K1        | 販売中
 静音キーボード S2              | 販売中
 テンキーレスキーボード T3      | 販売中
 薄型キーボード L4              | 販売終了
 ワイヤレスマウス M1            | 販売中
 ゲーミングマウス G5            | 販売中
 トラックボール TB              | 販売中
 有線マウス W0                  | 販売終了
 USB-C ケーブル 1m              | 販売中
 USB-C ケーブル 2m              | 販売中
 HDMI ケーブル 2m               | 販売中
 Lightning - usb-c 変換ケーブル | 販売中
 USB ハブ 4ポート               | 販売中
 モニターアーム                 | 販売中
 Web カメラ HD                  | 販売中
 ドッキングステーション         | 販売中
 SQL 実践入門                   | 販売中
 PostgreSQL 徹底解説            | 販売中
 Java 設計パターン              | 販売中
 snake_case で書く Python       | 販売中
 Docker 入門 旧版               | 販売終了
 Web API 設計                   | 販売中
 果汁100%オレンジジュース       | 販売中
 緑茶 500ml                     | 販売中
 ドリップコーヒー 10袋          | 販売中
 ミネラルウォーター 2L 6本      | 販売中
 エナジードリンク 250ml         | 販売終了
 炭酸水 500ml 24本              | 販売中
 アルゴリズム図鑑               | 販売中
 キーボード用パームレスト       | 販売終了
(30 rows)
```

## Q1-7-06 ★★

```sql
SELECT name, price,
       CASE WHEN price >= 5000 THEN '高'
            WHEN price >= 1000 THEN '中'
       END AS 価格帯
FROM products;
```

実行結果:

```
              name              | price | 価格帯 
--------------------------------+-------+--------
 メカニカルキーボード K1        | 24800 | 高
 静音キーボード S2              |  9800 | 高
 テンキーレスキーボード T3      | 12800 | 高
 薄型キーボード L4              |  5000 | 高
 ワイヤレスマウス M1            |  3980 | 中
 ゲーミングマウス G5            |  9800 | 高
 トラックボール TB              |  7980 | 高
 有線マウス W0                  |  1000 | 中
 USB-C ケーブル 1m              |  1280 | 中
 USB-C ケーブル 2m              |  1580 | 中
 HDMI ケーブル 2m               |  1480 | 中
 Lightning - usb-c 変換ケーブル |  1980 | 中
 USB ハブ 4ポート               |  2480 | 中
 モニターアーム                 | 19800 | 高
 Web カメラ HD                  |  4980 | 中
 ドッキングステーション         | 15800 | 高
 SQL 実践入門                   |  3200 | 中
 PostgreSQL 徹底解説            |  4800 | 中
 Java 設計パターン              |  3800 | 中
 snake_case で書く Python       |  2800 | 中
 Docker 入門 旧版               |  2600 | 中
 Web API 設計                   |  3500 | 中
 果汁100%オレンジジュース       |   180 | (null)
 緑茶 500ml                     |   150 | (null)
 ドリップコーヒー 10袋          |   980 | (null)
 ミネラルウォーター 2L 6本      |  1080 | 中
 エナジードリンク 250ml         |   220 | (null)
 炭酸水 500ml 24本              |  2380 | 中
 アルゴリズム図鑑               |  2980 | 中
 キーボード用パームレスト       |  1980 | 中
(30 rows)
```

**解説**

- 1,000 円未満の商品（果汁100%オレンジジュースなど）は、価格帯が NULL になりました。
- どの WHEN の条件も true にならず、ELSE もないので、CASE の値は NULL になります。
- 表示用の区分では、ELSE を書いて「低」や「その他」を明示するほうが、意図が伝わります。

## Q1-7-07 ★★

```sql
SELECT name, price,
       CASE WHEN price >= 1000 THEN '中'
            WHEN price >= 5000 THEN '高'
            ELSE '低'
       END AS 価格帯
FROM products;
```

実行結果:

```
              name              | price | 価格帯 
--------------------------------+-------+--------
 メカニカルキーボード K1        | 24800 | 中
 静音キーボード S2              |  9800 | 中
 テンキーレスキーボード T3      | 12800 | 中
 薄型キーボード L4              |  5000 | 中
 ワイヤレスマウス M1            |  3980 | 中
 ゲーミングマウス G5            |  9800 | 中
 トラックボール TB              |  7980 | 中
 有線マウス W0                  |  1000 | 中
 USB-C ケーブル 1m              |  1280 | 中
 USB-C ケーブル 2m              |  1580 | 中
 HDMI ケーブル 2m               |  1480 | 中
 Lightning - usb-c 変換ケーブル |  1980 | 中
 USB ハブ 4ポート               |  2480 | 中
 モニターアーム                 | 19800 | 中
 Web カメラ HD                  |  4980 | 中
 ドッキングステーション         | 15800 | 中
 SQL 実践入門                   |  3200 | 中
 PostgreSQL 徹底解説            |  4800 | 中
 Java 設計パターン              |  3800 | 中
 snake_case で書く Python       |  2800 | 中
 Docker 入門 旧版               |  2600 | 中
 Web API 設計                   |  3500 | 中
 果汁100%オレンジジュース       |   180 | 低
 緑茶 500ml                     |   150 | 低
 ドリップコーヒー 10袋          |   980 | 低
 ミネラルウォーター 2L 6本      |  1080 | 中
 エナジードリンク 250ml         |   220 | 低
 炭酸水 500ml 24本              |  2380 | 中
 アルゴリズム図鑑               |  2980 | 中
 キーボード用パームレスト       |  1980 | 中
(30 rows)
```

**何がおかしいか**

- 24,800 円のメカニカルキーボード K1 などが「中」になっていて、「高」の商品が 1 件もありません。

**理由**

- CASE は上から順に評価し、最初に true になった WHEN の結果を返します。
- 5,000 円以上の商品は、1 つ目の `price >= 1000` の時点で true になります。そのため「中」に決まり、2 つ目の `price >= 5000` は評価されません。
- 範囲の条件は、狭い（厳しい）ものから順に書きます（Q1-7-01 の解答）。

## Q1-7-08 ★★

```sql
SELECT name, birth_date,
       CASE birth_date WHEN NULL THEN '未登録' ELSE '登録済み' END AS 誕生日
FROM customers;
```

実行結果:

```
    name     | birth_date |  誕生日  
-------------+------------+----------
 山田 太郎   | 1985-04-12 | 登録済み
 鈴木 花子   | 1992-08-03 | 登録済み
 佐藤 健     | 1978-11-25 | 登録済み
 高橋 美咲   | 1995-02-14 | 登録済み
 田中 一郎   | (null)     | 登録済み
 伊藤 さくら | 1988-06-30 | 登録済み
 渡辺 翔     | 2000-01-01 | 登録済み
 中村 由美   | 1983-09-17 | 登録済み
 小林 大輔   | (null)     | 登録済み
 加藤 愛     | 1997-03-08 | 登録済み
 吉田 拓海   | 1990-12-31 | 登録済み
 山本 真理   | 1975-07-22 | 登録済み
 松本 蓮     | 2001-05-19 | 登録済み
 井上 陽菜   | (null)     | 登録済み
 佐藤 健     | 1999-10-04 | 登録済み
 木村 修     | 1968-01-15 | 登録済み
 林 結衣     | 1994-04-01 | 登録済み
 清水 悠斗   | (null)     | 登録済み
 森 美月     | 1989-08-08 | 登録済み
 池田 誠     | 1981-02-28 | 登録済み
(20 rows)
```

**理由**

- 単純 CASE は、`birth_date = NULL` のように `=` で比べます。
- `=` の片方が NULL だと、比較の結果は true ではなく NULL（不明）になります（1-3）。そのため、birth_date が NULL の行でも `WHEN NULL` には一致せず、ELSE の「登録済み」になります。
- 全員が「登録済み」になってしまいました。Q1-7-04 のように、検索 CASE で `WHEN birth_date IS NULL` と書きます。

## Q1-7-09 ★★

1\. エラーになる理由

```sql
SELECT name, CASE WHEN price >= 5000 THEN price ELSE '対象外' END AS 高額商品の価格 FROM products;
```

実行結果:

```
ERROR:  invalid input syntax for type integer: "対象外"
LINE 1: ...ECT name, CASE WHEN price >= 5000 THEN price ELSE '対象外' E...
                                                             ^
```

- CASE の分岐の結果は、1 つの型に変換できる必要があります。
- `'対象外'` は型を指定していない文字列の定数（unknown 型）なので、もう一方の分岐の price の型（integer）に合わせて解釈されます。
- 「対象外」は integer として解釈できないので、エラーになります。

2\. 直した SQL

```sql
SELECT name, CASE WHEN price >= 5000 THEN price::text ELSE '対象外' END AS 高額商品の価格 FROM products;
```

実行結果:

```
              name              | 高額商品の価格 
--------------------------------+----------------
 メカニカルキーボード K1        | 24800
 静音キーボード S2              | 9800
 テンキーレスキーボード T3      | 12800
 薄型キーボード L4              | 5000
 ワイヤレスマウス M1            | 対象外
 ゲーミングマウス G5            | 9800
 トラックボール TB              | 7980
 有線マウス W0                  | 対象外
 USB-C ケーブル 1m              | 対象外
 USB-C ケーブル 2m              | 対象外
 HDMI ケーブル 2m               | 対象外
 Lightning - usb-c 変換ケーブル | 対象外
 USB ハブ 4ポート               | 対象外
 モニターアーム                 | 19800
 Web カメラ HD                  | 対象外
 ドッキングステーション         | 15800
 SQL 実践入門                   | 対象外
 PostgreSQL 徹底解説            | 対象外
 Java 設計パターン              | 対象外
 snake_case で書く Python       | 対象外
 Docker 入門 旧版               | 対象外
 Web API 設計                   | 対象外
 果汁100%オレンジジュース       | 対象外
 緑茶 500ml                     | 対象外
 ドリップコーヒー 10袋          | 対象外
 ミネラルウォーター 2L 6本      | 対象外
 エナジードリンク 250ml         | 対象外
 炭酸水 500ml 24本              | 対象外
 アルゴリズム図鑑               | 対象外
 キーボード用パームレスト       | 対象外
(30 rows)
```

**解説**

- price を文字列に変換して、両方の分岐を文字列にそろえました。
- 結果は文字列になるので、この列で数値として並べ替えたり、計算したりはできなくなります（1-5 の Q1-5-12）。
- 数値のまま扱いたいなら、「対象外」の代わりに NULL を返す（ELSE を書かない）方法もあります。

```sql
SELECT name, CASE WHEN price >= 5000 THEN price END AS 高額商品の価格 FROM products;
```

実行結果:

```
              name              | 高額商品の価格 
--------------------------------+----------------
 メカニカルキーボード K1        |          24800
 静音キーボード S2              |           9800
 テンキーレスキーボード T3      |          12800
 薄型キーボード L4              |           5000
 ワイヤレスマウス M1            |         (null)
 ゲーミングマウス G5            |           9800
 トラックボール TB              |           7980
 有線マウス W0                  |         (null)
 USB-C ケーブル 1m              |         (null)
 USB-C ケーブル 2m              |         (null)
 HDMI ケーブル 2m               |         (null)
 Lightning - usb-c 変換ケーブル |         (null)
 USB ハブ 4ポート               |         (null)
 モニターアーム                 |          19800
 Web カメラ HD                  |         (null)
 ドッキングステーション         |          15800
 SQL 実践入門                   |         (null)
 PostgreSQL 徹底解説            |         (null)
 Java 設計パターン              |         (null)
 snake_case で書く Python       |         (null)
 Docker 入門 旧版               |         (null)
 Web API 設計                   |         (null)
 果汁100%オレンジジュース       |         (null)
 緑茶 500ml                     |         (null)
 ドリップコーヒー 10袋          |         (null)
 ミネラルウォーター 2L 6本      |         (null)
 エナジードリンク 250ml         |         (null)
 炭酸水 500ml 24本              |         (null)
 アルゴリズム図鑑               |         (null)
 キーボード用パームレスト       |         (null)
(30 rows)
```

## Q1-7-10 ★★

```sql
SELECT id, status, ordered_at
FROM orders
ORDER BY CASE status WHEN 'pending' THEN 1
                     WHEN 'shipped' THEN 2
                     WHEN 'delivered' THEN 3
                     WHEN 'cancelled' THEN 4
         END,
         ordered_at;
```

実行結果:

```
 id |  status   |       ordered_at       
----+-----------+------------------------
 54 | pending   | 2026-05-30 15:00:00+09
 55 | pending   | 2026-06-01 12:05:00+09
 56 | pending   | 2026-06-07 20:10:00+09
 57 | pending   | 2026-06-12 09:40:00+09
 58 | pending   | 2026-06-18 18:30:00+09
 59 | pending   | 2026-06-23 21:50:00+09
 60 | pending   | 2026-06-29 10:15:00+09
 48 | shipped   | 2026-04-18 21:10:00+09
 49 | shipped   | 2026-04-27 13:50:00+09
 50 | shipped   | 2026-05-02 11:20:00+09
 51 | shipped   | 2026-05-09 19:45:00+09
 52 | shipped   | 2026-05-16 07:55:00+09
 53 | shipped   | 2026-05-23 22:15:00+09
  1 | delivered | 2025-01-08 19:42:00+09
  2 | delivered | 2025-01-15 12:10:00+09
  3 | delivered | 2025-01-27 21:05:00+09
  4 | delivered | 2025-02-03 08:20:00+09
  5 | delivered | 2025-02-11 22:47:00+09
  7 | delivered | 2025-03-05 10:15:00+09
  8 | delivered | 2025-03-18 20:00:00+09
  9 | delivered | 2025-03-29 16:40:00+09
 10 | delivered | 2025-04-02 09:05:00+09
 11 | delivered | 2025-04-14 23:10:00+09
 12 | delivered | 2025-04-26 11:55:00+09
 13 | delivered | 2025-05-06 14:25:00+09
 15 | delivered | 2025-05-30 07:45:00+09
 16 | delivered | 2025-06-09 18:15:00+09
 17 | delivered | 2025-06-17 12:00:00+09
 18 | delivered | 2025-06-28 21:35:00+09
 19 | delivered | 2025-07-04 10:50:00+09
 21 | delivered | 2025-07-26 15:20:00+09
 22 | delivered | 2025-09-02 19:00:00+09
 23 | delivered | 2025-09-13 11:30:00+09
 24 | delivered | 2025-09-27 20:45:00+09
 25 | delivered | 2025-10-01 00:15:00+09
 26 | delivered | 2025-10-10 13:40:00+09
 27 | delivered | 2025-10-21 21:25:00+09
 28 | delivered | 2025-10-30 09:10:00+09
 29 | delivered | 2025-11-05 17:35:00+09
 30 | delivered | 2025-11-16 20:50:00+09
 33 | delivered | 2025-12-12 19:55:00+09
 35 | delivered | 2025-12-28 16:05:00+09
 36 | delivered | 2026-01-07 14:45:00+09
 37 | delivered | 2026-01-19 21:15:00+09
 38 | delivered | 2026-01-30 08:30:00+09
 40 | delivered | 2026-02-14 20:00:00+09
 39 | delivered | 2026-02-14 20:00:00+09
 41 | delivered | 2026-02-20 11:45:00+09
 42 | delivered | 2026-02-27 22:30:00+09
 43 | delivered | 2026-03-01 08:40:00+09
 44 | delivered | 2026-03-12 13:05:00+09
 46 | delivered | 2026-04-03 10:25:00+09
 47 | delivered | 2026-04-11 20:35:00+09
  6 | cancelled | 2025-02-24 13:30:00+09
 14 | cancelled | 2025-05-19 20:30:00+09
 20 | cancelled | 2025-07-15 22:05:00+09
 31 | cancelled | 2025-11-28 23:40:00+09
 32 | cancelled | 2025-12-03 12:20:00+09
 34 | cancelled | 2025-12-20 10:30:00+09
 45 | cancelled | 2026-03-24 19:20:00+09
(60 rows)
```

**解説**

- `ORDER BY status` だと、文字列の順（cancelled → delivered → pending → shipped）になります。業務上の順序にするには、CASE で順番を表す数値に置き換えて並べます。
- 2 つ目のキーの ordered_at で、同じステータスの中を古い順に並べています。
- 注文 39 と 40 は ordered_at がまったく同じなので、この 2 行の順序は決まりません（1-4）。上の結果では 40 → 39 ですが、逆になっても正解です。順序を決めたいときは、3 つ目のキーに `id` を加えます。
- 業務上の順序が決まっている値は、実際のシステムでは、順序を持つマスタテーブルを作って結合（Phase 3）することもあります。

## Q1-7-11 ★★★

```sql
SELECT id, status, shipped_at - ordered_at AS 出荷までの時間,
       CASE WHEN shipped_at IS NULL THEN '未出荷'
            WHEN shipped_at - ordered_at < interval '1 day' THEN '1日未満'
            WHEN shipped_at - ordered_at < interval '2 days' THEN '1日以上2日未満'
            ELSE '2日以上'
       END AS 出荷区分
FROM orders
WHERE id BETWEEN 44 AND 60
ORDER BY id;
```

実行結果:

```
 id |  status   | 出荷までの時間  |    出荷区分    
----+-----------+-----------------+----------------
 44 | delivered | 1 day 01:55:00  | 1日以上2日未満
 45 | cancelled | (null)          | 未出荷
 46 | delivered | 3 days 02:35:00 | 2日以上
 47 | delivered | 16:25:00        | 1日未満
 48 | shipped   | 2 days 12:50:00 | 2日以上
 49 | shipped   | 1 day 20:10:00  | 1日以上2日未満
 50 | shipped   | 1 day 03:40:00  | 1日以上2日未満
 51 | shipped   | 1 day 17:15:00  | 1日以上2日未満
 52 | shipped   | 1 day 07:05:00  | 1日以上2日未満
 53 | shipped   | 1 day 14:45:00  | 1日以上2日未満
 54 | pending   | (null)          | 未出荷
 55 | pending   | (null)          | 未出荷
 56 | pending   | (null)          | 未出荷
 57 | pending   | (null)          | 未出荷
 58 | pending   | (null)          | 未出荷
 59 | pending   | (null)          | 未出荷
 60 | pending   | (null)          | 未出荷
(17 rows)
```

**解説**

- 未出荷の行では、`shipped_at - ordered_at` が NULL になり、どの `<` の条件も true になりません。
  - 未出荷の判定（`WHEN shipped_at IS NULL`）がなければ、ELSE の「2日以上」になってしまいます（下の「よくある誤り」）。
  - 未出荷の判定は、ELSE より前であれば、どの位置に書いても結果は同じです。`<` の条件は NULL の行では true にならないので、評価が後ろの `IS NULL` まで進むからです。
  - それでも、特別な場合（未出荷）を最初に書いておくと、「NULL の行をどう扱うか」が読み手にすぐ伝わります。
- 範囲の条件は、狭いもの（1 日未満）から順に書いています。
- interval どうしも `<` で比べられます。

**よくある誤り**: 未出荷の判定を書き忘れる

```sql
SELECT id, status, shipped_at - ordered_at AS 出荷までの時間,
       CASE WHEN shipped_at - ordered_at < interval '1 day' THEN '1日未満'
            WHEN shipped_at - ordered_at < interval '2 days' THEN '1日以上2日未満'
            ELSE '2日以上'
       END AS 出荷区分
FROM orders
WHERE id BETWEEN 54 AND 60
ORDER BY id;
```

実行結果:

```
 id | status  | 出荷までの時間 | 出荷区分 
----+---------+----------------+----------
 54 | pending | (null)         | 2日以上
 55 | pending | (null)         | 2日以上
 56 | pending | (null)         | 2日以上
 57 | pending | (null)         | 2日以上
 58 | pending | (null)         | 2日以上
 59 | pending | (null)         | 2日以上
 60 | pending | (null)         | 2日以上
(7 rows)
```

## Q1-7-12 ★★★

```sql
SELECT id, name, stock, discontinued_at,
       CASE WHEN discontinued_at IS NOT NULL AND stock > 0 THEN '在庫処分'
            WHEN discontinued_at IS NULL AND stock = 0 THEN '欠品（要発注）'
            ELSE '確認'
       END AS 対応
FROM products
WHERE discontinued_at IS NOT NULL OR stock = 0
ORDER BY id;
```

実行結果:

```
 id |           name            | stock |    discontinued_at     |      対応      
----+---------------------------+-------+------------------------+----------------
  3 | テンキーレスキーボード T3 |     0 | (null)                 | 欠品（要発注）
  4 | 薄型キーボード L4         |    25 | 2025-12-31 18:00:00+09 | 在庫処分
  8 | 有線マウス W0             |   100 | 2025-06-30 12:00:00+09 | 在庫処分
 11 | HDMI ケーブル 2m          |     0 | (null)                 | 欠品（要発注）
 15 | Web カメラ HD             |     0 | (null)                 | 欠品（要発注）
 21 | Docker 入門 旧版          |     3 | 2025-03-31 10:00:00+09 | 在庫処分
 27 | エナジードリンク 250ml    |   120 | 2026-03-31 17:00:00+09 | 在庫処分
 30 | キーボード用パームレスト  |    35 | 2026-05-31 18:00:00+09 | 在庫処分
(8 rows)
```

**解説**

- WHEN の条件には、AND や OR を使った複合的な条件を書けます。
- 今のデータには「販売終了で在庫も 0」の商品がないので、「確認」は 1 件もありません。ただし、将来そうした商品ができたときに NULL にならないように、ELSE を書いています。
- WHERE と CASE で、同じ列を使った条件を組み合わせています。
  - WHERE: どの行を対象にするか
  - CASE: 対象の行をどう分類するか

## 追加問題（Q1-7-13〜28）

## Q1-7-13 ★

```sql
SELECT id, payment,
       CASE payment
           WHEN 'cash' THEN '現金'
           WHEN 'card' THEN 'カード'
           WHEN 'qr' THEN 'QR決済'
       END AS 支払い
FROM sales
WHERE id BETWEEN 1 AND 10;
```

実行結果:

```
 id | payment | 支払い 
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

**解説**

- 1 つの列の値ごとに結果を変えるときは、単純 CASE が短く書けます。
- payment には CHECK 制約で 3 つの値しか入らないので、ELSE を書かなくても NULL にはなりません。ただし、値の種類が増えたときに気付けるように、`ELSE 'その他'` を書いておく考え方もあります。

## Q1-7-14 ★

```sql
SELECT id, item, quantity,
       CASE WHEN quantity = 1 THEN '単品' ELSE '複数' END AS 区分
FROM sales
WHERE id BETWEEN 1 AND 10;
```

実行結果:

```
 id |     item     | quantity | 区分 
----+--------------+----------+------
  1 | おにぎり 鮭  |        2 | 複数
  2 | ボールペン   |        1 | 単品
  3 | 弁当 幕の内  |        3 | 複数
  4 | 文庫本       |        1 | 単品
  5 | コーヒー 缶  |        5 | 複数
  6 | おにぎり 鮭  |        5 | 複数
  7 | コーヒー 缶  |        2 | 複数
  8 | カップ麺     |        2 | 複数
  9 | ノート A5    |        1 | 単品
 10 | サンドイッチ |        1 | 単品
(10 rows)
```

**別解**: 単純 CASE

```sql
SELECT id, item, quantity,
       CASE quantity WHEN 1 THEN '単品' ELSE '複数' END AS 区分
FROM sales
WHERE id BETWEEN 1 AND 10;
```

実行結果:

```
 id |     item     | quantity | 区分 
----+--------------+----------+------
  1 | おにぎり 鮭  |        2 | 複数
  2 | ボールペン   |        1 | 単品
  3 | 弁当 幕の内  |        3 | 複数
  4 | 文庫本       |        1 | 単品
  5 | コーヒー 缶  |        5 | 複数
  6 | おにぎり 鮭  |        5 | 複数
  7 | コーヒー 缶  |        2 | 複数
  8 | カップ麺     |        2 | 複数
  9 | ノート A5    |        1 | 単品
 10 | サンドイッチ |        1 | 単品
(10 rows)
```

## Q1-7-15 ★

```sql
SELECT name, prefecture,
       CASE WHEN prefecture IN ('東京都', '神奈川県') THEN '関東'
            WHEN prefecture IN ('大阪府', '京都府') THEN '関西'
            ELSE 'その他'
       END AS 地域
FROM customers;
```

実行結果:

```
    name     | prefecture |  地域  
-------------+------------+--------
 山田 太郎   | 東京都     | 関東
 鈴木 花子   | 東京都     | 関東
 佐藤 健     | 大阪府     | 関西
 高橋 美咲   | 神奈川県   | 関東
 田中 一郎   | 愛知県     | その他
 伊藤 さくら | 東京都     | 関東
 渡辺 翔     | 福岡県     | その他
 中村 由美   | 大阪府     | 関西
 小林 大輔   | 北海道     | その他
 加藤 愛     | 大阪府     | 関西
 吉田 拓海   | 神奈川県   | 関東
 山本 真理   | 東京都     | 関東
 松本 蓮     | 愛知県     | その他
 井上 陽菜   | 京都府     | 関西
 佐藤 健     | 東京都     | 関東
 木村 修     | 福岡県     | その他
 林 結衣     | 大阪府     | 関西
 清水 悠斗   | 東京都     | 関東
 森 美月     | 神奈川県   | 関東
 池田 誠     | 沖縄県     | その他
(20 rows)
```

**解説**

- WHEN の条件には、IN（1-2）も書けます。
- 単純 CASE で書く場合は、`WHEN '東京都' THEN '関東' WHEN '神奈川県' THEN '関東' ...` のように、値ごとに WHEN を分けて書く必要があります。

## Q1-7-16 ★

```sql
SELECT id, store,
       CASE WHEN staff IS NULL THEN '（なし）' ELSE staff END AS 担当
FROM sales
WHERE id BETWEEN 1 AND 10;
```

実行結果:

```
 id |   store    |   担当   
----+------------+----------
  1 | 渋谷店     | 上田
  2 | 渋谷店     | 青木
  3 | 梅田店     | 菊地
  4 | 梅田店     | 岡本
  5 | オンライン | （なし）
  6 | 渋谷店     | 上田
  7 | 博多店     | 工藤
  8 | 渋谷店     | 上田
  9 | 梅田店     | 菊地
 10 | 渋谷店     | 青木
(10 rows)
```

**別解**: COALESCE

```sql
SELECT id, store, COALESCE(staff, '（なし）') AS 担当
FROM sales
WHERE id BETWEEN 1 AND 10;
```

実行結果:

```
 id |   store    |   担当   
----+------------+----------
  1 | 渋谷店     | 上田
  2 | 渋谷店     | 青木
  3 | 梅田店     | 菊地
  4 | 梅田店     | 岡本
  5 | オンライン | （なし）
  6 | 渋谷店     | 上田
  7 | 博多店     | 工藤
  8 | 渋谷店     | 上田
  9 | 梅田店     | 菊地
 10 | 渋谷店     | 青木
(10 rows)
```

**解説**

- 「NULL なら別の値」は、COALESCE（1-3）で短く書けます。
- `CASE staff WHEN NULL THEN ...` と書くと、NULL は判定できません（Q1-7-08）。

## Q1-7-17 ★

```sql
SELECT name, released_on,
       CASE WHEN released_on >= '2025-01-01' THEN '新商品' ELSE '定番' END AS 区分
FROM products;
```

実行結果:

```
              name              | released_on |  区分  
--------------------------------+-------------+--------
 メカニカルキーボード K1        | 2024-03-01  | 定番
 静音キーボード S2              | 2024-06-15  | 定番
 テンキーレスキーボード T3      | 2025-02-01  | 新商品
 薄型キーボード L4              | 2023-09-01  | 定番
 ワイヤレスマウス M1            | 2024-01-10  | 定番
 ゲーミングマウス G5            | 2025-04-01  | 新商品
 トラックボール TB              | 2024-11-01  | 定番
 有線マウス W0                  | 2022-05-01  | 定番
 USB-C ケーブル 1m              | 2023-04-01  | 定番
 USB-C ケーブル 2m              | 2023-04-01  | 定番
 HDMI ケーブル 2m               | 2023-08-01  | 定番
 Lightning - usb-c 変換ケーブル | 2024-02-01  | 定番
 USB ハブ 4ポート               | 2024-05-01  | 定番
 モニターアーム                 | 2025-01-15  | 新商品
 Web カメラ HD                  | 2024-09-01  | 定番
 ドッキングステーション         | 2024-08-01  | 定番
 SQL 実践入門                   | 2024-10-01  | 定番
 PostgreSQL 徹底解説            | 2025-03-01  | 新商品
 Java 設計パターン              | 2023-11-01  | 定番
 snake_case で書く Python       | 2025-06-01  | 新商品
 Docker 入門 旧版               | 2022-10-01  | 定番
 Web API 設計                   | 2025-08-01  | 新商品
 果汁100%オレンジジュース       | 2024-04-01  | 定番
 緑茶 500ml                     | 2024-04-01  | 定番
 ドリップコーヒー 10袋          | 2024-07-01  | 定番
 ミネラルウォーター 2L 6本      | 2024-04-01  | 定番
 エナジードリンク 250ml         | 2025-05-01  | 新商品
 炭酸水 500ml 24本              | 2024-04-01  | 定番
 アルゴリズム図鑑               | 2026-02-01  | 新商品
 キーボード用パームレスト       | 2025-09-01  | 新商品
(30 rows)
```

**解説**

- `'2025-01-01'` は、released_on（date）と比べるときに date として解釈されます（1-5）。
- released_on は NOT NULL なので、ELSE に NULL の行が入ることはありません。

## Q1-7-18 ★

```sql
SELECT id, item, quantity * unit_price AS 金額,
       CASE WHEN quantity * unit_price >= 3000 THEN '高額'
            WHEN quantity * unit_price >= 1000 THEN '中'
            ELSE '少額'
       END AS 金額区分
FROM sales
WHERE id BETWEEN 1 AND 10;
```

実行結果:

```
 id |     item     | 金額 | 金額区分 
----+--------------+------+----------
  1 | おにぎり 鮭  |  320 | 少額
  2 | ボールペン   |  120 | 少額
  3 | 弁当 幕の内  | 2040 | 中
  4 | 文庫本       |  780 | 少額
  5 | コーヒー 缶  |  650 | 少額
  6 | おにぎり 鮭  |  800 | 少額
  7 | コーヒー 缶  |  260 | 少額
  8 | カップ麺     |  440 | 少額
  9 | ノート A5    |  180 | 少額
 10 | サンドイッチ |  380 | 少額
(10 rows)
```

**解説**

- WHEN の条件には、式（`quantity * unit_price`）も書けます。
- SELECT で付けた別名 `金額` を、同じ SELECT の CASE の中で使うことはできません。式をそのまま書きます。

## Q1-7-19 ★

```sql
SELECT id, name,
       CASE WHEN referrer_id IS NULL THEN '直接' ELSE '紹介' END AS 登録経路
FROM customers;
```

実行結果:

```
 id |    name     | 登録経路 
----+-------------+----------
  1 | 山田 太郎   | 直接
  2 | 鈴木 花子   | 紹介
  3 | 佐藤 健     | 直接
  4 | 高橋 美咲   | 紹介
  5 | 田中 一郎   | 直接
  6 | 伊藤 さくら | 紹介
  7 | 渡辺 翔     | 直接
  8 | 中村 由美   | 直接
  9 | 小林 大輔   | 直接
 10 | 加藤 愛     | 紹介
 11 | 吉田 拓海   | 直接
 12 | 山本 真理   | 直接
 13 | 松本 蓮     | 紹介
 14 | 井上 陽菜   | 直接
 15 | 佐藤 健     | 直接
 16 | 木村 修     | 直接
 17 | 林 結衣     | 紹介
 18 | 清水 悠斗   | 直接
 19 | 森 美月     | 直接
 20 | 池田 誠     | 直接
(20 rows)
```

## Q1-7-20 ★★

```sql
SELECT id, discount,
       CASE WHEN discount IS NULL THEN '記録なし'
            WHEN discount = 0 THEN '値引きなし'
            ELSE '値引きあり'
       END AS 値引き
FROM sales
WHERE id BETWEEN 1 AND 15;
```

実行結果:

```
 id | discount |   値引き   
----+----------+------------
  1 |   (null) | 記録なし
  2 |   (null) | 記録なし
  3 |   (null) | 記録なし
  4 |      500 | 値引きあり
  5 |   (null) | 記録なし
  6 |   (null) | 記録なし
  7 |   (null) | 記録なし
  8 |   (null) | 記録なし
  9 |   (null) | 記録なし
 10 |   (null) | 記録なし
 11 |        0 | 値引きなし
 12 |   (null) | 記録なし
 13 |        0 | 値引きなし
 14 |   (null) | 記録なし
 15 |   (null) | 記録なし
(15 rows)
```

問題の SQL:

```sql
SELECT id, discount,
       CASE WHEN discount > 0 THEN '値引きあり' ELSE '値引きなし' END AS 値引き
FROM sales
WHERE id BETWEEN 1 AND 15;
```

実行結果:

```
 id | discount |   値引き   
----+----------+------------
  1 |   (null) | 値引きなし
  2 |   (null) | 値引きなし
  3 |   (null) | 値引きなし
  4 |      500 | 値引きあり
  5 |   (null) | 値引きなし
  6 |   (null) | 値引きなし
  7 |   (null) | 値引きなし
  8 |   (null) | 値引きなし
  9 |   (null) | 値引きなし
 10 |   (null) | 値引きなし
 11 |        0 | 値引きなし
 12 |   (null) | 値引きなし
 13 |        0 | 値引きなし
 14 |   (null) | 値引きなし
 15 |   (null) | 値引きなし
(15 rows)
```

**解説**

- 問題の SQL では、discount が NULL の行も「値引きなし」になっています。
- discount が NULL のとき、`discount > 0` は NULL になり、true ではありません（1-3）。そのため ELSE に進み、「値引きなし」になります。
- 「記録がない」と「値引きしなかった」は、別の意味です。NULL を区別したいときは、最初に `IS NULL` の WHEN を書きます。

## Q1-7-21 ★★

```sql
SELECT id, quantity * unit_price AS 金額, discount,
       quantity * unit_price - CASE WHEN discount IS NULL THEN 0 ELSE discount END AS 値引き後
FROM sales
WHERE id BETWEEN 1 AND 15;
```

実行結果:

```
 id | 金額 | discount | 値引き後 
----+------+----------+----------
  1 |  320 |   (null) |      320
  2 |  120 |   (null) |      120
  3 | 2040 |   (null) |     2040
  4 |  780 |      500 |      280
  5 |  650 |   (null) |      650
  6 |  800 |   (null) |      800
  7 |  260 |   (null) |      260
  8 |  440 |   (null) |      440
  9 |  180 |   (null) |      180
 10 |  380 |   (null) |      380
 11 |  320 |        0 |      320
 12 |  360 |   (null) |      360
 13 | 1980 |        0 |     1980
 14 | 1360 |   (null) |     1360
 15 | 3800 |   (null) |     3800
(15 rows)
```

**別解**: COALESCE

```sql
SELECT id, quantity * unit_price AS 金額, discount,
       quantity * unit_price - COALESCE(discount, 0) AS 値引き後
FROM sales
WHERE id BETWEEN 1 AND 15;
```

実行結果:

```
 id | 金額 | discount | 値引き後 
----+------+----------+----------
  1 |  320 |   (null) |      320
  2 |  120 |   (null) |      120
  3 | 2040 |   (null) |     2040
  4 |  780 |      500 |      280
  5 |  650 |   (null) |      650
  6 |  800 |   (null) |      800
  7 |  260 |   (null) |      260
  8 |  440 |   (null) |      440
  9 |  180 |   (null) |      180
 10 |  380 |   (null) |      380
 11 |  320 |        0 |      320
 12 |  360 |   (null) |      360
 13 | 1980 |        0 |     1980
 14 | 1360 |   (null) |     1360
 15 | 3800 |   (null) |     3800
(15 rows)
```

**解説**

- CASE は式なので、計算の途中にも書けます。
- `quantity * unit_price - discount` と書くと、discount が NULL の行は値引き後の金額も NULL になります（1-3）。

## Q1-7-22 ★★

```sql
SELECT id, store, payment
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
  AND CASE WHEN store = 'オンライン' THEN payment = 'card'
           ELSE payment = 'cash'
      END;
```

実行結果:

```
 id  |   store    | payment 
-----+------------+---------
 110 | 博多店     | cash
 111 | 梅田店     | cash
 112 | オンライン | card
 113 | オンライン | card
 114 | 渋谷店     | cash
 115 | オンライン | card
 116 | 梅田店     | cash
 117 | オンライン | card
 118 | オンライン | card
 120 | 渋谷店     | cash
(10 rows)
```

**別解**: AND と OR

```sql
SELECT id, store, payment
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
  AND ((store = 'オンライン' AND payment = 'card')
       OR (store <> 'オンライン' AND payment = 'cash'));
```

実行結果:

```
 id  |   store    | payment 
-----+------------+---------
 110 | 博多店     | cash
 111 | 梅田店     | cash
 112 | オンライン | card
 113 | オンライン | card
 114 | 渋谷店     | cash
 115 | オンライン | card
 116 | 梅田店     | cash
 117 | オンライン | card
 118 | オンライン | card
 120 | 渋谷店     | cash
(10 rows)
```

**解説**

- CASE の結果は boolean（`payment = 'card'` などの比較の結果）でもかまいません。WHERE には、boolean の値になる式を書けます。
- 別解で、OR 全体を囲む外側の括弧を外すと、AND が OR より先に結び付く（1-2）ので、日付の条件がオンラインの側にしか効かなくなります。次のように、6 月 25 日より前の現金の売上まで出てきます。

```sql
SELECT id, store, payment, sold_on
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
  AND (store = 'オンライン' AND payment = 'card')
   OR (store <> 'オンライン' AND payment = 'cash')
ORDER BY id
LIMIT 5;
```

実行結果:

```
 id | store  | payment |  sold_on   
----+--------+---------+------------
  7 | 博多店 | cash    | 2026-04-05
  8 | 渋谷店 | cash    | 2026-04-06
  9 | 梅田店 | cash    | 2026-04-07
 10 | 渋谷店 | cash    | 2026-04-07
 13 | 渋谷店 | cash    | 2026-04-12
(5 rows)
```

- 内側の `(store = 'オンライン' AND payment = 'card')` の括弧は、外しても意味は変わりません（AND が先に結び付くので）。読みやすさのために付けています。
- 条件が単純なら、別解の AND と OR の方が読みやすいことが多いです。CASE は、分岐が多いときに向いています。

## Q1-7-23 ★★

```sql
SELECT id, store, item
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
ORDER BY CASE store
             WHEN '渋谷店' THEN 1
             WHEN '梅田店' THEN 2
             WHEN '博多店' THEN 3
             WHEN 'オンライン' THEN 4
         END,
         id;
```

実行結果:

```
 id  |   store    |        item        
-----+------------+--------------------
 114 | 渋谷店     | おにぎり 鮭
 120 | 渋谷店     | コーヒー 缶
 111 | 梅田店     | 技術書
 116 | 梅田店     | 週刊誌
 110 | 博多店     | モバイルバッテリー
 119 | 博多店     | コーヒー 缶
 112 | オンライン | カップ麺
 113 | オンライン | カップ麺
 115 | オンライン | ノート A5
 117 | オンライン | カップ麺
 118 | オンライン | イヤホン
(11 rows)
```

**解説**

- `ORDER BY store` だと、文字列の照合順序で並ぶので、業務上の順序にはなりません（1-4）。CASE で番号に置き換えて並べます（README の 6 節）。
- 2 つ目のキーの `id` で、同じ店舗の中の順序を決めています。

## Q1-7-24 ★★

```sql
SELECT id, payment, quantity * unit_price AS 金額,
       CASE payment
           WHEN 'cash' THEN 0
           WHEN 'card' THEN round(quantity * unit_price * 0.03)
           WHEN 'qr' THEN round(quantity * unit_price * 0.02)
       END AS 手数料
FROM sales
WHERE id BETWEEN 1 AND 10;
```

実行結果:

```
 id | payment | 金額 | 手数料 
----+---------+------+--------
  1 | card    |  320 |     10
  2 | card    |  120 |      4
  3 | qr      | 2040 |     41
  4 | card    |  780 |     23
  5 | card    |  650 |     20
  6 | qr      |  800 |     16
  7 | cash    |  260 |      0
  8 | cash    |  440 |      0
  9 | cash    |  180 |      0
 10 | cash    |  380 |      0
(10 rows)
```

**解説**

- `quantity * unit_price * 0.03` は、integer と numeric の掛け算なので numeric になります（1-5）。`round` で四捨五入しています（1-6）。
- 分岐の結果は、`0`（integer）と `round(...)`（numeric）が混ざっていますが、数値どうしなので 1 つの型（numeric）にそろえられます（README の 5 節）。数値と文字列を混ぜたときのようなエラーにはなりません。`pg_typeof` で確かめると、次のとおりです。

```sql
SELECT pg_typeof(CASE WHEN true THEN 0 ELSE round(1 * 0.03) END) AS 型;
```

実行結果:

```
   型    
---------
 numeric
(1 row)
```

- 典型的な誤答: `quantity * unit_price * 3 / 100`。integer どうしの割り算になり、小数点以下が切り捨てられます（1-5）。四捨五入にはなりません。

## Q1-7-25 ★★

```sql
SELECT name, email,
       CASE WHEN email ILIKE '%.jp' THEN 'jp' ELSE 'その他' END AS ドメイン
FROM customers;
```

実行結果:

```
    name     |             email             | ドメイン 
-------------+-------------------------------+----------
 山田 太郎   | taro.yamada@example.com       | その他
 鈴木 花子   | hanako.suzuki@example.jp      | jp
 佐藤 健     | ken.sato@example.com          | その他
 高橋 美咲   | misaki.takahashi@example.com  | その他
 田中 一郎   | ichiro.tanaka@example.jp      | jp
 伊藤 さくら | sakura.ito@example.com        | その他
 渡辺 翔     | sho.watanabe@example.com      | その他
 中村 由美   | yumi.nakamura@Example.JP      | jp
 小林 大輔   | daisuke.kobayashi@example.com | その他
 加藤 愛     | ai.kato@example.jp            | jp
 吉田 拓海   | takumi.yoshida@example.com    | その他
 山本 真理   | mari.yamamoto@EXAMPLE.com     | その他
 松本 蓮     | ren.matsumoto@example.com     | その他
 井上 陽菜   | hina.inoue@example.jp         | jp
 佐藤 健     | ken.sato2@example.jp          | jp
 木村 修     | osamu.kimura@example.com      | その他
 林 結衣     | yui.hayashi@example.com       | その他
 清水 悠斗   | yuto.shimizu@example.com      | その他
 森 美月     | mizuki.mori@example.jp        | jp
 池田 誠     | makoto.ikeda@example.com      | その他
(20 rows)
```

LIKE で書いた場合:

```sql
SELECT name, email,
       CASE WHEN email LIKE '%.jp' THEN 'jp' ELSE 'その他' END AS ドメイン
FROM customers;
```

実行結果:

```
    name     |             email             | ドメイン 
-------------+-------------------------------+----------
 山田 太郎   | taro.yamada@example.com       | その他
 鈴木 花子   | hanako.suzuki@example.jp      | jp
 佐藤 健     | ken.sato@example.com          | その他
 高橋 美咲   | misaki.takahashi@example.com  | その他
 田中 一郎   | ichiro.tanaka@example.jp      | jp
 伊藤 さくら | sakura.ito@example.com        | その他
 渡辺 翔     | sho.watanabe@example.com      | その他
 中村 由美   | yumi.nakamura@Example.JP      | その他
 小林 大輔   | daisuke.kobayashi@example.com | その他
 加藤 愛     | ai.kato@example.jp            | jp
 吉田 拓海   | takumi.yoshida@example.com    | その他
 山本 真理   | mari.yamamoto@EXAMPLE.com     | その他
 松本 蓮     | ren.matsumoto@example.com     | その他
 井上 陽菜   | hina.inoue@example.jp         | jp
 佐藤 健     | ken.sato2@example.jp          | jp
 木村 修     | osamu.kimura@example.com      | その他
 林 結衣     | yui.hayashi@example.com       | その他
 清水 悠斗   | yuto.shimizu@example.com      | その他
 森 美月     | mizuki.mori@example.jp        | jp
 池田 誠     | makoto.ikeda@example.com      | その他
(20 rows)
```

**解説**

- 中村 由美さんのメールアドレスは `yumi.nakamura@Example.JP` で、大文字の `.JP` で終わっています。LIKE は大文字と小文字を区別するので、「その他」になります。
- ILIKE（PostgreSQL 拡張）は大文字と小文字を区別しないので、「jp」になります（1-2）。
- 別解: `lower(email) LIKE '%.jp'`（1-6 の lower で小文字にそろえてから比べる）でも同じ結果になります。

## Q1-7-26 ★★

```sql
SELECT name, birth_date,
       CASE WHEN birth_date IS NULL THEN '未登録'
            ELSE (EXTRACT(year FROM birth_date)::integer / 10 * 10) || '年代'
       END AS 年代
FROM customers;
```

実行結果:

```
    name     | birth_date |   年代   
-------------+------------+----------
 山田 太郎   | 1985-04-12 | 1980年代
 鈴木 花子   | 1992-08-03 | 1990年代
 佐藤 健     | 1978-11-25 | 1970年代
 高橋 美咲   | 1995-02-14 | 1990年代
 田中 一郎   | (null)     | 未登録
 伊藤 さくら | 1988-06-30 | 1980年代
 渡辺 翔     | 2000-01-01 | 2000年代
 中村 由美   | 1983-09-17 | 1980年代
 小林 大輔   | (null)     | 未登録
 加藤 愛     | 1997-03-08 | 1990年代
 吉田 拓海   | 1990-12-31 | 1990年代
 山本 真理   | 1975-07-22 | 1970年代
 松本 蓮     | 2001-05-19 | 2000年代
 井上 陽菜   | (null)     | 未登録
 佐藤 健     | 1999-10-04 | 1990年代
 木村 修     | 1968-01-15 | 1960年代
 林 結衣     | 1994-04-01 | 1990年代
 清水 悠斗   | (null)     | 未登録
 森 美月     | 1989-08-08 | 1980年代
 池田 誠     | 1981-02-28 | 1980年代
(20 rows)
```

**解説**

- `EXTRACT(year FROM birth_date)::integer / 10 * 10` は、integer どうしの割り算で小数点以下が切り捨てられることを使って、1985 → 198 → 1980 としています（1-5）。
- `||` で文字列とつなぐと、数値は文字列として連結されます。
- `CASE WHEN birth_date IS NULL` がないと、NULL の行は `||` の結果も NULL になります（1-6）。「未登録」と表示するために、CASE で先に NULL を分けています。

**別解**: 年代ごとに WHEN を並べる

```sql
SELECT name, birth_date,
       CASE WHEN birth_date IS NULL THEN '未登録'
            WHEN birth_date < '1970-01-01' THEN '1960年代'
            WHEN birth_date < '1980-01-01' THEN '1970年代'
            WHEN birth_date < '1990-01-01' THEN '1980年代'
            WHEN birth_date < '2000-01-01' THEN '1990年代'
            ELSE '2000年代'
       END AS 年代
FROM customers;
```

実行結果:

```
    name     | birth_date |   年代   
-------------+------------+----------
 山田 太郎   | 1985-04-12 | 1980年代
 鈴木 花子   | 1992-08-03 | 1990年代
 佐藤 健     | 1978-11-25 | 1970年代
 高橋 美咲   | 1995-02-14 | 1990年代
 田中 一郎   | (null)     | 未登録
 伊藤 さくら | 1988-06-30 | 1980年代
 渡辺 翔     | 2000-01-01 | 2000年代
 中村 由美   | 1983-09-17 | 1980年代
 小林 大輔   | (null)     | 未登録
 加藤 愛     | 1997-03-08 | 1990年代
 吉田 拓海   | 1990-12-31 | 1990年代
 山本 真理   | 1975-07-22 | 1970年代
 松本 蓮     | 2001-05-19 | 2000年代
 井上 陽菜   | (null)     | 未登録
 佐藤 健     | 1999-10-04 | 1990年代
 木村 修     | 1968-01-15 | 1960年代
 林 結衣     | 1994-04-01 | 1990年代
 清水 悠斗   | (null)     | 未登録
 森 美月     | 1989-08-08 | 1980年代
 池田 誠     | 1981-02-28 | 1980年代
(20 rows)
```

- 別解は、今のデータ（1968〜2001 年生まれ）に合わせて WHEN を並べています。1950 年代以前の顧客が登録されると、「1960年代」と誤って表示されます。年代が増えても直さずに済むのは、解答の書き方です。

## Q1-7-27 ★★★

```sql
SELECT id, sold_on, category,
       CASE WHEN category IN ('食品', '飲料') THEN
                CASE WHEN EXTRACT(isodow FROM sold_on) IN (6, 7) THEN '週末割' ELSE '通常' END
            ELSE '対象外'
       END AS 週末割
FROM sales
WHERE sold_on BETWEEN '2026-06-01' AND '2026-06-10';
```

実行結果:

```
 id |  sold_on   | category | 週末割 
----+------------+----------+--------
 77 | 2026-06-02 | 飲料     | 通常
 78 | 2026-06-04 | 雑貨     | 対象外
 79 | 2026-06-04 | 書籍     | 対象外
 80 | 2026-06-04 | 食品     | 通常
 81 | 2026-06-05 | 書籍     | 対象外
 82 | 2026-06-05 | 飲料     | 通常
 83 | 2026-06-07 | 飲料     | 週末割
 84 | 2026-06-07 | 飲料     | 週末割
 85 | 2026-06-07 | 食品     | 週末割
 86 | 2026-06-08 | 食品     | 通常
 87 | 2026-06-08 | 飲料     | 通常
 88 | 2026-06-09 | 雑貨     | 対象外
 89 | 2026-06-09 | 食品     | 通常
 90 | 2026-06-09 | 雑貨     | 対象外
 91 | 2026-06-09 | 雑貨     | 対象外
 92 | 2026-06-10 | 書籍     | 対象外
 93 | 2026-06-10 | 雑貨     | 対象外
(17 rows)
```

**別解**: 1 つの CASE で書く

```sql
SELECT id, sold_on, category,
       CASE WHEN category NOT IN ('食品', '飲料') THEN '対象外'
            WHEN EXTRACT(isodow FROM sold_on) IN (6, 7) THEN '週末割'
            ELSE '通常'
       END AS 週末割
FROM sales
WHERE sold_on BETWEEN '2026-06-01' AND '2026-06-10';
```

実行結果:

```
 id |  sold_on   | category | 週末割 
----+------------+----------+--------
 77 | 2026-06-02 | 飲料     | 通常
 78 | 2026-06-04 | 雑貨     | 対象外
 79 | 2026-06-04 | 書籍     | 対象外
 80 | 2026-06-04 | 食品     | 通常
 81 | 2026-06-05 | 書籍     | 対象外
 82 | 2026-06-05 | 飲料     | 通常
 83 | 2026-06-07 | 飲料     | 週末割
 84 | 2026-06-07 | 飲料     | 週末割
 85 | 2026-06-07 | 食品     | 週末割
 86 | 2026-06-08 | 食品     | 通常
 87 | 2026-06-08 | 飲料     | 通常
 88 | 2026-06-09 | 雑貨     | 対象外
 89 | 2026-06-09 | 食品     | 通常
 90 | 2026-06-09 | 雑貨     | 対象外
 91 | 2026-06-09 | 雑貨     | 対象外
 92 | 2026-06-10 | 書籍     | 対象外
 93 | 2026-06-10 | 雑貨     | 対象外
(17 rows)
```

**解説**

- CASE の結果に、別の CASE を書けます（CASE は式なので）。条件が 2 段階になっているときは、そのまま入れ子にすると読みやすくなります。
- 別解は、「対象外」を先に判定しています。2 つ目の WHEN に進むのは食品か飲料の行だけなので、分類の条件を繰り返さずに済みます（README の 4 節の、上から順に評価される性質を使っています）。
- `EXTRACT(isodow ...)` は、月曜を 1、日曜を 7 とする曜日の番号です（公式ドキュメント「Date/Time Functions and Operators」）。1-6 の `dow`（日曜が 0、土曜が 6）で書くなら `IN (0, 6)` です。

## Q1-7-28 ★★★

```sql
SELECT id, name, category_id, stock, price,
       CASE WHEN category_id = 9 THEN round(price * 1.1)::integer
            WHEN stock >= 100 THEN round(price * 0.9)::integer
       END AS 新価格
FROM products
WHERE category_id = 9 OR stock >= 100
ORDER BY id;
```

実行結果:

```
 id |           name            | category_id | stock | price | 新価格 
----+---------------------------+-------------+-------+-------+--------
  8 | 有線マウス W0             |           4 |   100 |  1000 |    900
  9 | USB-C ケーブル 1m         |           5 |   200 |  1280 |   1152
 10 | USB-C ケーブル 2m         |           5 |   150 |  1580 |   1422
 23 | 果汁100%オレンジジュース  |           9 |   300 |   180 |    198
 24 | 緑茶 500ml                |           9 |   500 |   150 |    165
 25 | ドリップコーヒー 10袋     |           9 |    80 |   980 |   1078
 26 | ミネラルウォーター 2L 6本 |           9 |    40 |  1080 |   1188
 27 | エナジードリンク 250ml    |           9 |   120 |   220 |    242
 28 | 炭酸水 500ml 24本         |           9 |    35 |  2380 |   2618
(9 rows)
```

WHEN の順序を入れ替えた場合:

```sql
SELECT id, name, category_id, stock, price,
       CASE WHEN stock >= 100 THEN round(price * 0.9)::integer
            WHEN category_id = 9 THEN round(price * 1.1)::integer
       END AS 新価格
FROM products
WHERE category_id = 9 OR stock >= 100
ORDER BY id;
```

実行結果:

```
 id |           name            | category_id | stock | price | 新価格 
----+---------------------------+-------------+-------+-------+--------
  8 | 有線マウス W0             |           4 |   100 |  1000 |    900
  9 | USB-C ケーブル 1m         |           5 |   200 |  1280 |   1152
 10 | USB-C ケーブル 2m         |           5 |   150 |  1580 |   1422
 23 | 果汁100%オレンジジュース  |           9 |   300 |   180 |    162
 24 | 緑茶 500ml                |           9 |   500 |   150 |    135
 25 | ドリップコーヒー 10袋     |           9 |    80 |   980 |   1078
 26 | ミネラルウォーター 2L 6本 |           9 |    40 |  1080 |   1188
 27 | エナジードリンク 250ml    |           9 |   120 |   220 |    198
 28 | 炭酸水 500ml 24本         |           9 |    35 |  2380 |   2618
(9 rows)
```

**解説**

- 結果が変わるのは、飲料で在庫も 100 以上の商品 23・24・27 です。両方の条件に当てはまります。
- CASE は、最初に true になった WHEN の結果を返し、残りの WHEN は評価しません（README の 4 節）。そのため、先に書いた方のルールが適用されます。
- 「値上げを優先する」というルールなので、飲料の WHEN を先に書く解答が正しい方です。
- WHERE で対象の行を絞っているので、どの WHEN にも当てはまらない行はなく、ELSE を省略しても NULL にはなりません。
- `price * 1.1` は numeric なので、`round` で四捨五入してから `::integer` で integer にしています（1-5）。
