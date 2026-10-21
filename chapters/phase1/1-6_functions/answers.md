# 1-6 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。

## Q1-6-01 ★

```sql
SELECT email, lower(email) AS 小文字 FROM customers;
```

実行結果:

```
             email             |            小文字             
-------------------------------+-------------------------------
 taro.yamada@example.com       | taro.yamada@example.com
 hanako.suzuki@example.jp      | hanako.suzuki@example.jp
 ken.sato@example.com          | ken.sato@example.com
 misaki.takahashi@example.com  | misaki.takahashi@example.com
 ichiro.tanaka@example.jp      | ichiro.tanaka@example.jp
 sakura.ito@example.com        | sakura.ito@example.com
 sho.watanabe@example.com      | sho.watanabe@example.com
 yumi.nakamura@Example.JP      | yumi.nakamura@example.jp
 daisuke.kobayashi@example.com | daisuke.kobayashi@example.com
 ai.kato@example.jp            | ai.kato@example.jp
 takumi.yoshida@example.com    | takumi.yoshida@example.com
 mari.yamamoto@EXAMPLE.com     | mari.yamamoto@example.com
 ren.matsumoto@example.com     | ren.matsumoto@example.com
 hina.inoue@example.jp         | hina.inoue@example.jp
 ken.sato2@example.jp          | ken.sato2@example.jp
 osamu.kimura@example.com      | osamu.kimura@example.com
 yui.hayashi@example.com       | yui.hayashi@example.com
 yuto.shimizu@example.com      | yuto.shimizu@example.com
 mizuki.mori@example.jp        | mizuki.mori@example.jp
 makoto.ikeda@example.com      | makoto.ikeda@example.com
(20 rows)
```

**解説**

- `lower` は、DB のロケールの規則に従って小文字にします。
- メールアドレスの比較や重複チェックでは、大文字・小文字の違いで別物と判定されないように、小文字にそろえてから比べることがよくあります（Q1-6-07）。

## Q1-6-02 ★

```sql
SELECT name, length(name) AS 文字数 FROM products;
```

実行結果:

```
              name              | 文字数 
--------------------------------+--------
 メカニカルキーボード K1        |     13
 静音キーボード S2              |     10
 テンキーレスキーボード T3      |     14
 薄型キーボード L4              |     10
 ワイヤレスマウス M1            |     11
 ゲーミングマウス G5            |     11
 トラックボール TB              |     10
 有線マウス W0                  |      8
 USB-C ケーブル 1m              |     13
 USB-C ケーブル 2m              |     13
 HDMI ケーブル 2m               |     12
 Lightning - usb-c 変換ケーブル |     24
 USB ハブ 4ポート               |     11
 モニターアーム                 |      7
 Web カメラ HD                  |     10
 ドッキングステーション         |     11
 SQL 実践入門                   |      8
 PostgreSQL 徹底解説            |     15
 Java 設計パターン              |     11
 snake_case で書く Python       |     21
 Docker 入門 旧版               |     12
 Web API 設計                   |     10
 果汁100%オレンジジュース       |     14
 緑茶 500ml                     |      8
 ドリップコーヒー 10袋          |     12
 ミネラルウォーター 2L 6本      |     15
 エナジードリンク 250ml         |     14
 炭酸水 500ml 24本              |     13
 アルゴリズム図鑑               |      8
 キーボード用パームレスト       |     12
(30 rows)
```

**解説**

- `length` は、バイト数ではなく文字数を返します。日本語も 1 文字を 1 と数えます。空白も 1 文字です。

## Q1-6-03 ★

```sql
SELECT name, split_part(email, '@', 2) AS ドメイン FROM customers;
```

実行結果:

```
    name     |  ドメイン   
-------------+-------------
 山田 太郎   | example.com
 鈴木 花子   | example.jp
 佐藤 健     | example.com
 高橋 美咲   | example.com
 田中 一郎   | example.jp
 伊藤 さくら | example.com
 渡辺 翔     | example.com
 中村 由美   | Example.JP
 小林 大輔   | example.com
 加藤 愛     | example.jp
 吉田 拓海   | example.com
 山本 真理   | EXAMPLE.com
 松本 蓮     | example.com
 井上 陽菜   | example.jp
 佐藤 健     | example.jp
 木村 修     | example.com
 林 結衣     | example.com
 清水 悠斗   | example.com
 森 美月     | example.jp
 池田 誠     | example.com
(20 rows)
```

**解説**

- `split_part(文字列, 区切り, n)` は、区切りで分けた n 番目（1 から数える）を返します。`@` で分けた 2 番目がドメインです。
- ドメインの大文字・小文字は、元のまま（`Example.JP` など）です。そろえたい場合は `lower(split_part(email, '@', 2))` とします。

## Q1-6-04 ★

```sql
SELECT name, price, round(price * 1.1) AS 税込価格 FROM products;
```

実行結果:

```
              name              | price | 税込価格 
--------------------------------+-------+----------
 メカニカルキーボード K1        | 24800 |    27280
 静音キーボード S2              |  9800 |    10780
 テンキーレスキーボード T3      | 12800 |    14080
 薄型キーボード L4              |  5000 |     5500
 ワイヤレスマウス M1            |  3980 |     4378
 ゲーミングマウス G5            |  9800 |    10780
 トラックボール TB              |  7980 |     8778
 有線マウス W0                  |  1000 |     1100
 USB-C ケーブル 1m              |  1280 |     1408
 USB-C ケーブル 2m              |  1580 |     1738
 HDMI ケーブル 2m               |  1480 |     1628
 Lightning - usb-c 変換ケーブル |  1980 |     2178
 USB ハブ 4ポート               |  2480 |     2728
 モニターアーム                 | 19800 |    21780
 Web カメラ HD                  |  4980 |     5478
 ドッキングステーション         | 15800 |    17380
 SQL 実践入門                   |  3200 |     3520
 PostgreSQL 徹底解説            |  4800 |     5280
 Java 設計パターン              |  3800 |     4180
 snake_case で書く Python       |  2800 |     3080
 Docker 入門 旧版               |  2600 |     2860
 Web API 設計                   |  3500 |     3850
 果汁100%オレンジジュース       |   180 |      198
 緑茶 500ml                     |   150 |      165
 ドリップコーヒー 10袋          |   980 |     1078
 ミネラルウォーター 2L 6本      |  1080 |     1188
 エナジードリンク 250ml         |   220 |      242
 炭酸水 500ml 24本              |  2380 |     2618
 アルゴリズム図鑑               |  2980 |     3278
 キーボード用パームレスト       |  1980 |     2178
(30 rows)
```

**解説**

- `round(値)` は四捨五入して整数にします。このデータでは、どの商品も税込価格がちょうど整数になるので、1-1 の結果（`27280.0`）から小数点以下が消えただけに見えます。
- 端数の扱いを変えたいときは、`trunc`（切り捨て）や `ceil`（切り上げ）を使います。8% の場合で比べると、違いが分かります。

```sql
SELECT name, price * 1.08 AS 税込, round(price * 1.08) AS 四捨五入, trunc(price * 1.08) AS 切り捨て, ceil(price * 1.08) AS 切り上げ FROM products WHERE category_id = 9;
```

実行結果:

```
           name            |  税込   | 四捨五入 | 切り捨て | 切り上げ 
---------------------------+---------+----------+----------+----------
 果汁100%オレンジジュース  |  194.40 |      194 |      194 |      195
 緑茶 500ml                |  162.00 |      162 |      162 |      162
 ドリップコーヒー 10袋     | 1058.40 |     1058 |     1058 |     1059
 ミネラルウォーター 2L 6本 | 1166.40 |     1166 |     1166 |     1167
 エナジードリンク 250ml    |  237.60 |      238 |      237 |      238
 炭酸水 500ml 24本         | 2570.40 |     2570 |     2570 |     2571
(6 rows)
```

## Q1-6-05 ★

```sql
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初 FROM orders WHERE ordered_at >= '2026-06-01';
```

実行結果:

```
 id |       ordered_at       |          月初          
----+------------------------+------------------------
 55 | 2026-06-01 12:05:00+09 | 2026-06-01 00:00:00+09
 56 | 2026-06-07 20:10:00+09 | 2026-06-01 00:00:00+09
 57 | 2026-06-12 09:40:00+09 | 2026-06-01 00:00:00+09
 58 | 2026-06-18 18:30:00+09 | 2026-06-01 00:00:00+09
 59 | 2026-06-23 21:50:00+09 | 2026-06-01 00:00:00+09
 60 | 2026-06-29 10:15:00+09 | 2026-06-01 00:00:00+09
(6 rows)
```

**解説**

- 月の途中の日時が、その月の 1 日 0 時に切り詰められます。
- 月ごとに件数を数える（Phase 2 の GROUP BY）ときの「月」のキーとして使います。

## Q1-6-06 ★

```sql
SELECT name, EXTRACT(year FROM birth_date) AS 生まれ年 FROM customers;
```

実行結果:

```
    name     | 生まれ年 
-------------+----------
 山田 太郎   |     1985
 鈴木 花子   |     1992
 佐藤 健     |     1978
 高橋 美咲   |     1995
 田中 一郎   |   (null)
 伊藤 さくら |     1988
 渡辺 翔     |     2000
 中村 由美   |     1983
 小林 大輔   |   (null)
 加藤 愛     |     1997
 吉田 拓海   |     1990
 山本 真理   |     1975
 松本 蓮     |     2001
 井上 陽菜   |   (null)
 佐藤 健     |     1999
 木村 修     |     1968
 林 結衣     |     1994
 清水 悠斗   |   (null)
 森 美月     |     1989
 池田 誠     |     1981
(20 rows)
```

**解説**

- 誕生日が未登録（NULL）の顧客は、生まれ年も NULL になりました。EXTRACT に NULL を渡すと、結果も NULL です。
- `EXTRACT(year FROM birth_date)` の型は numeric です（`pg_typeof` で確かめられます）。

## Q1-6-07 ★★

```sql
SELECT id, name, email FROM customers WHERE lower(email) LIKE '%@example.jp';
```

実行結果:

```
 id |   name    |          email           
----+-----------+--------------------------
  2 | 鈴木 花子 | hanako.suzuki@example.jp
  5 | 田中 一郎 | ichiro.tanaka@example.jp
  8 | 中村 由美 | yumi.nakamura@Example.JP
 10 | 加藤 愛   | ai.kato@example.jp
 14 | 井上 陽菜 | hina.inoue@example.jp
 15 | 佐藤 健   | ken.sato2@example.jp
 19 | 森 美月   | mizuki.mori@example.jp
(7 rows)
```

**解説**

- `lower(email)` で小文字にそろえてから LIKE で比べるので、`yumi.nakamura@Example.JP`（id 8）も含まれて 7 件になります。
- この書き方は、ILIKE（PostgreSQL 拡張）を使わないので、ほかのデータベースでも同じ考え方で書けます。

**別解**: ドメインだけを取り出して比べる

```sql
SELECT id, name, email FROM customers WHERE lower(split_part(email, '@', 2)) = 'example.jp';
```

実行結果:

```
 id |   name    |          email           
----+-----------+--------------------------
  2 | 鈴木 花子 | hanako.suzuki@example.jp
  5 | 田中 一郎 | ichiro.tanaka@example.jp
  8 | 中村 由美 | yumi.nakamura@Example.JP
 10 | 加藤 愛   | ai.kato@example.jp
 14 | 井上 陽菜 | hina.inoue@example.jp
 15 | 佐藤 健   | ken.sato2@example.jp
 19 | 森 美月   | mizuki.mori@example.jp
(7 rows)
```

## Q1-6-08 ★★

```sql
SELECT id, ordered_at, shipped_at, shipped_at - ordered_at AS 出荷までの時間 FROM orders WHERE id BETWEEN 44 AND 50;
```

実行結果:

```
 id |       ordered_at       |       shipped_at       | 出荷までの時間  
----+------------------------+------------------------+-----------------
 44 | 2026-03-12 13:05:00+09 | 2026-03-13 15:00:00+09 | 1 day 01:55:00
 45 | 2026-03-24 19:20:00+09 | (null)                 | (null)
 46 | 2026-04-03 10:25:00+09 | 2026-04-06 13:00:00+09 | 3 days 02:35:00
 47 | 2026-04-11 20:35:00+09 | 2026-04-12 13:00:00+09 | 16:25:00
 48 | 2026-04-18 21:10:00+09 | 2026-04-21 10:00:00+09 | 2 days 12:50:00
 49 | 2026-04-27 13:50:00+09 | 2026-04-29 10:00:00+09 | 1 day 20:10:00
 50 | 2026-05-02 11:20:00+09 | 2026-05-03 15:00:00+09 | 1 day 03:40:00
(7 rows)
```

**解説**

- timestamptz どうしの引き算は interval（時間の長さ）になります。`1 day 01:55:00` は 1 日と 1 時間 55 分です。
- 未出荷（shipped_at が NULL）の注文 45 は、引き算の結果も NULL です。
- 「何日で出荷したか」を区分する問題は、1-7（CASE）で扱います。

## Q1-6-09 ★★

```sql
SELECT id, name, birth_date, age(date '2026-09-25', birth_date) AS 経過, EXTRACT(year FROM age(date '2026-09-25', birth_date)) AS 満年齢 FROM customers WHERE id IN (1, 5, 7, 11);
```

実行結果:

```
 id |   name    | birth_date |          経過           | 満年齢 
----+-----------+------------+-------------------------+--------
  1 | 山田 太郎 | 1985-04-12 | 41 years 5 mons 13 days |     41
  5 | 田中 一郎 | (null)     | (null)                  | (null)
  7 | 渡辺 翔   | 2000-01-01 | 26 years 8 mons 24 days |     26
 11 | 吉田 拓海 | 1990-12-31 | 35 years 8 mons 25 days |     35
(4 rows)
```

**解説**

- `age(基準日, 誕生日)` の結果から、EXTRACT で年数だけを取り出すと、満年齢になります。
- 基準日を `date '2026-09-25'` と固定しているので、いつ実行しても同じ結果になります。
- `age(birth_date)` のように引数を 1 つにすると、現在の日付が基準になり、実行する日によって結果が変わります。
- 誕生日が未登録の顧客（id 5）は NULL です。

## Q1-6-10 ★★

1\. 注文月

```sql
SELECT id, to_char(ordered_at, 'YYYY-MM') AS 注文月 FROM orders WHERE ordered_at >= '2026-06-01';
```

実行結果:

```
 id | 注文月  
----+---------
 55 | 2026-06
 56 | 2026-06
 57 | 2026-06
 58 | 2026-06
 59 | 2026-06
 60 | 2026-06
(6 rows)
```

2\. 表示価格

```sql
SELECT name, to_char(price, 'FM999,999') || '円' AS 表示価格 FROM products;
```

実行結果:

```
              name              | 表示価格 
--------------------------------+----------
 メカニカルキーボード K1        | 24,800円
 静音キーボード S2              | 9,800円
 テンキーレスキーボード T3      | 12,800円
 薄型キーボード L4              | 5,000円
 ワイヤレスマウス M1            | 3,980円
 ゲーミングマウス G5            | 9,800円
 トラックボール TB              | 7,980円
 有線マウス W0                  | 1,000円
 USB-C ケーブル 1m              | 1,280円
 USB-C ケーブル 2m              | 1,580円
 HDMI ケーブル 2m               | 1,480円
 Lightning - usb-c 変換ケーブル | 1,980円
 USB ハブ 4ポート               | 2,480円
 モニターアーム                 | 19,800円
 Web カメラ HD                  | 4,980円
 ドッキングステーション         | 15,800円
 SQL 実践入門                   | 3,200円
 PostgreSQL 徹底解説            | 4,800円
 Java 設計パターン              | 3,800円
 snake_case で書く Python       | 2,800円
 Docker 入門 旧版               | 2,600円
 Web API 設計                   | 3,500円
 果汁100%オレンジジュース       | 180円
 緑茶 500ml                     | 150円
 ドリップコーヒー 10袋          | 980円
 ミネラルウォーター 2L 6本      | 1,080円
 エナジードリンク 250ml         | 220円
 炭酸水 500ml 24本              | 2,380円
 アルゴリズム図鑑               | 2,980円
 キーボード用パームレスト       | 1,980円
(30 rows)
```

**解説**

- 1 の to_char は、セッションのタイムゾーン（Asia/Tokyo）の日時をもとに書式を整えます（Q1-6-12）。
- 2 の `FM` を付けないと、パターンの桁数に合わせて先頭に空白が入ります（`   24,800円` のように）。
- パターンの `9` の数が足りないと、数値を正しく表示できません。桁数に余裕を持たせてください。

```sql
SELECT to_char(1234567, 'FM999,999') AS 桁が足りない, to_char(1234567, 'FM9,999,999') AS 桁が足りる;
```

実行結果:

```
 桁が足りない | 桁が足りる 
--------------+------------
 ###,###      | 1,234,567
(1 row)
```
- 表示用の整形は、SQL ではなくアプリケーション側で行うことも多いです。SQL でやるか、アプリでやるかは、プロジェクトの方針に合わせます。

## Q1-6-11 ★★

```sql
SELECT id, name || '（紹介者 id: ' || referrer_id || '）' AS 連結演算子, concat(name, '（紹介者 id: ', referrer_id, '）') AS concat関数 FROM customers WHERE id IN (1, 2);
```

実行結果:

```
 id |        連結演算子         |        concat関数         
----+---------------------------+---------------------------
  1 | (null)                    | 山田 太郎（紹介者 id: ）
  2 | 鈴木 花子（紹介者 id: 1） | 鈴木 花子（紹介者 id: 1）
(2 rows)
```

**解説**

- id 1 は紹介者がいない（referrer_id が NULL）ので、`||` の結果は全体が NULL になります。
- concat は NULL を無視して連結するので、`山田 太郎（紹介者 id: ）` になります。
- どちらも、紹介者がいない場合の表示としては不十分です。紹介者がいない場合に「なし」と表示したいなら、COALESCE（1-3）や CASE（1-7）と組み合わせます。

```sql
SELECT id, name || '（紹介者 id: ' || COALESCE(referrer_id::text, 'なし') || '）' AS 表示 FROM customers WHERE id IN (1, 2);
```

実行結果:

```
 id |             表示             
----+------------------------------
  1 | 山田 太郎（紹介者 id: なし）
  2 | 鈴木 花子（紹介者 id: 1）
(2 rows)
```

## Q1-6-12 ★★★

```sql
SELECT id, ordered_at, to_char(ordered_at, 'YYYY-MM') AS 注文月_日本時間, to_char(ordered_at AT TIME ZONE 'UTC', 'YYYY-MM') AS "注文月_UTC" FROM orders WHERE to_char(ordered_at, 'YYYY-MM') <> to_char(ordered_at AT TIME ZONE 'UTC', 'YYYY-MM');
```

実行結果:

```
 id |       ordered_at       | 注文月_日本時間 | 注文月_UTC 
----+------------------------+-----------------+------------
 25 | 2025-10-01 00:15:00+09 | 2025-10         | 2025-09
 43 | 2026-03-01 08:40:00+09 | 2026-03         | 2026-02
(2 rows)
```

**解説**

- 注文 25（日本時間 10 月 1 日 0 時 15 分）と、注文 43（日本時間 3 月 1 日 8 時 40 分）の 2 件です。どちらも、UTC で見ると前の月の最終日になります。
- `ordered_at AT TIME ZONE 'UTC'` は、UTC で見た日時を、タイムゾーンなしの timestamp として返します。
- 日本時間の 0 時〜9 時（UTC の前日の 15 時〜24 時）に、月をまたぐ注文があると、月の区切り方で集計結果が変わります。

**別解**: 両方を timestamp にしてから月初に切り詰めて比べる

```sql
SELECT id, ordered_at, date_trunc('month', ordered_at AT TIME ZONE 'Asia/Tokyo') AS 月初_日本時間, date_trunc('month', ordered_at AT TIME ZONE 'UTC') AS "月初_UTC" FROM orders WHERE date_trunc('month', ordered_at AT TIME ZONE 'Asia/Tokyo') <> date_trunc('month', ordered_at AT TIME ZONE 'UTC');
```

実行結果:

```
 id |       ordered_at       |    月初_日本時間    |      月初_UTC       
----+------------------------+---------------------+---------------------
 25 | 2025-10-01 00:15:00+09 | 2025-10-01 00:00:00 | 2025-09-01 00:00:00
 43 | 2026-03-01 08:40:00+09 | 2026-03-01 00:00:00 | 2026-02-01 00:00:00
(2 rows)
```

**よくある誤り**: date_trunc の 3 番目の引数でタイムゾーンを渡して、結果どうしを比べる

```sql
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初_日本時間, date_trunc('month', ordered_at, 'UTC') AS "月初_UTC" FROM orders WHERE date_trunc('month', ordered_at) <> date_trunc('month', ordered_at, 'UTC') ORDER BY id LIMIT 3;
```

実行結果:

```
 id |       ordered_at       |     月初_日本時間      |        月初_UTC        
----+------------------------+------------------------+------------------------
  1 | 2025-01-08 19:42:00+09 | 2025-01-01 00:00:00+09 | 2025-01-01 09:00:00+09
  2 | 2025-01-15 12:10:00+09 | 2025-01-01 00:00:00+09 | 2025-01-01 09:00:00+09
  3 | 2025-01-27 21:05:00+09 | 2025-01-01 00:00:00+09 | 2025-01-01 09:00:00+09
(3 rows)
```

- 公式ドキュメントでは、date_trunc に 3 番目の引数でタイムゾーンを渡すと、そのタイムゾーンを基準に切り詰めると説明されています。ただし、結果は timestamptz、つまり**時刻**です。
  - 「UTC の月初」は、日本時間では月初の 9 時です（`2025-01-01 09:00:00+09`）。
  - 「日本時間の月初」は 0 時です。
- 同じ月でも時刻が違うので、`<>` は全行で真になり、60 件すべてが返ります（上の結果は、先頭の 3 件だけを表示しています）。
- 比べたいのは「何月か」なので、別解のように、両方をタイムゾーンなしの timestamp（そのタイムゾーンでの見た目の日時）にしてから切り詰めます。

## Q1-6-13 ★★★

```sql
SET TimeZone = 'UTC';
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初 FROM orders WHERE id IN (25, 43);
RESET TimeZone;
SHOW TimeZone;
```

実行結果:

```
 id |       ordered_at       |          月初          
----+------------------------+------------------------
 25 | 2025-09-30 15:15:00+00 | 2025-09-01 00:00:00+00
 43 | 2026-02-28 23:40:00+00 | 2026-02-01 00:00:00+00
(2 rows)

  TimeZone  
------------
 Asia/Tokyo
(1 row)
```

Asia/Tokyo のとき（比較のため）:

```sql
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初 FROM orders WHERE id IN (25, 43);
```

実行結果:

```
 id |       ordered_at       |          月初          
----+------------------------+------------------------
 25 | 2025-10-01 00:15:00+09 | 2025-10-01 00:00:00+09
 43 | 2026-03-01 08:40:00+09 | 2026-03-01 00:00:00+09
(2 rows)
```

**解説**

- タイムゾーンを UTC にすると、同じデータなのに、注文日時の表示も、date_trunc の結果（9 月 1 日、2 月 1 日）も変わります。
- date_trunc は、timestamptz を**セッションのタイムゾーン**で切り詰めるからです。
- **同じ SQL でも、セッションのタイムゾーンによって結果が変わります。** アプリケーションから接続するときも、接続ごとのタイムゾーンが何になっているかに注意が必要です（Phase 10 で扱います）。
- RESET で、DB に設定した既定値（Asia/Tokyo）に戻ります。A5M2 では、RESET をしないと、接続を切るまで UTC のままです。
