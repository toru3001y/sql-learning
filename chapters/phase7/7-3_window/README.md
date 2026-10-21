# 7-3 ウィンドウ関数

## 学習目標

- ウィンドウ関数と集約関数の違い（行が減らないこと）を説明できる
- PARTITION BY と ORDER BY で、ウィンドウ関数の計算の範囲と順序を指定できる
- row_number / rank / dense_rank を使い分け、グループごとの上位 N 件を求められる
- 累計・移動平均を求め、フレームの既定の範囲による落とし穴を避けられる
- lag / lead で前後の行の値を参照できる

テーブルの一覧は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. ウィンドウ関数とは

ウィンドウ関数は、現在の行に関係する複数の行を使って計算する関数です。集約関数と違い、行を 1 行にまとめず、元の行がそのまま残ります（公式ドキュメント「Window Functions」のチュートリアル）。

```sql
SELECT name, category_id, price,
       avg(price) OVER (PARTITION BY category_id) AS カテゴリの平均
FROM products
WHERE category_id IN (4, 5)
ORDER BY category_id, price;
```

実行結果:

```
              name              | category_id | price |    カテゴリの平均     
--------------------------------+-------------+-------+-----------------------
 有線マウス W0                  |           4 |  1000 | 5690.0000000000000000
 ワイヤレスマウス M1            |           4 |  3980 | 5690.0000000000000000
 トラックボール TB              |           4 |  7980 | 5690.0000000000000000
 ゲーミングマウス G5            |           4 |  9800 | 5690.0000000000000000
 USB-C ケーブル 1m              |           5 |  1280 | 1580.0000000000000000
 HDMI ケーブル 2m               |           5 |  1480 | 1580.0000000000000000
 USB-C ケーブル 2m              |           5 |  1580 | 1580.0000000000000000
 Lightning - usb-c 変換ケーブル |           5 |  1980 | 1580.0000000000000000
(8 rows)
```

- 商品の行はそのまま 8 行あり、それぞれの行に「同じカテゴリの平均価格」が付いています。GROUP BY では、カテゴリごとに 1 行にまとまってしまい、商品名と並べられません（2-2）。
- 関数の後ろに `OVER (...)` を書くと、ウィンドウ関数になります。avg や sum などの集約関数も、OVER を付けるとウィンドウ関数として動きます（同上）。

## 2. OVER () と PARTITION BY

- `OVER ()`: すべての行が 1 つのまとまり（パーティション）になります。
- `OVER (PARTITION BY 列)`: 列の値が同じ行ごとに、別々のパーティションになります。ウィンドウ関数は、現在の行と同じパーティションの行で計算されます（公式ドキュメント「Window Functions」のチュートリアル）。

```sql
SELECT store, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER () AS 全体の合計,
       sum(quantity * unit_price) OVER (PARTITION BY store) AS 店舗の合計
FROM sales
WHERE id <= 6
ORDER BY store, id;
```

実行結果:

```
   store    | id | 金額 | 全体の合計 | 店舗の合計 
------------+----+------+------------+------------
 オンライン |  5 |  650 |       4710 |        650
 梅田店     |  3 | 2040 |       4710 |       2820
 梅田店     |  4 |  780 |       4710 |       2820
 渋谷店     |  1 |  320 |       4710 |       1240
 渋谷店     |  2 |  120 |       4710 |       1240
 渋谷店     |  6 |  800 |       4710 |       1240
(6 rows)
```

- ウィンドウ関数が計算に使うのは、WHERE・GROUP BY・HAVING を通った後の行です。WHERE で除かれた行は見えません（同上）。上の「全体の合計」は、id が 6 以下の 6 行の合計です。

## 3. 順位

`OVER (ORDER BY ...)` を書くと、その順序で行を数えます。順位の関数は 3 つあり、同じ値の行（同順位）の扱いが違います（公式ドキュメント「Window Functions」）。

| 関数 | 同順位の扱い | 例（100, 90, 90, 80） |
|---|---|---|
| row_number() | 同じ値でも別の番号（どちらが先かは決まらない） | 1, 2, 3, 4 |
| rank() | 同じ順位にし、次の順位を飛ばす | 1, 2, 2, 4 |
| dense_rank() | 同じ順位にし、次の順位を飛ばさない | 1, 2, 2, 3 |

```sql
SELECT name, price,
       row_number() OVER (ORDER BY price DESC) AS row_number,
       rank()       OVER (ORDER BY price DESC) AS rank,
       dense_rank() OVER (ORDER BY price DESC) AS dense_rank
FROM products
WHERE price BETWEEN 7000 AND 13000
ORDER BY price DESC, name;
```

実行結果:

```
           name            | price | row_number | rank | dense_rank 
---------------------------+-------+------------+------+------------
 テンキーレスキーボード T3 | 12800 |          1 |    1 |          1
 ゲーミングマウス G5       |  9800 |          3 |    2 |          2
 静音キーボード S2         |  9800 |          2 |    2 |          2
 トラックボール TB         |  7980 |          4 |    4 |          3
(4 rows)
```

- 9,800 円の商品が 2 つあります。rank と dense_rank は同じ順位（2）ですが、row_number は 2 と 3 に分かれます。row_number で同じ値の行のどちらが先になるかは決まりません（公式ドキュメント「Window Functions」のチュートリアル）。
- ウィンドウの ORDER BY は、計算の順序を決めるだけで、結果の行の並び順は決めません。結果を並べるには、文の最後に ORDER BY を書きます（同上）。

## 4. グループごとの上位 N 件

ウィンドウ関数は、SELECT の列と ORDER BY にしか書けません。WHERE・GROUP BY・HAVING の後に計算されるからです（公式ドキュメント「Window Functions」のチュートリアル。2-4 の処理の順序）。

```sql
SELECT name, price, rank() OVER (ORDER BY price DESC) AS 順位
FROM products
WHERE rank() OVER (ORDER BY price DESC) <= 3;
```

実行結果:

```
ERROR:  window functions are not allowed in WHERE
LINE 3: WHERE rank() OVER (ORDER BY price DESC) <= 3;
              ^
```

順位で絞るには、CTE（7-1）かサブクエリで順位を先に求め、外側で絞ります（同上）。

```sql
WITH ranked AS (
    SELECT category_id, name, price,
           rank() OVER (PARTITION BY category_id ORDER BY price DESC) AS 順位
    FROM products
)
SELECT category_id, name, price, 順位
FROM ranked
WHERE 順位 <= 2
ORDER BY category_id, 順位;
```

実行結果:

```
 category_id |              name              | price | 順位 
-------------+--------------------------------+-------+------
           2 | モニターアーム                 | 19800 |    1
           2 | ドッキングステーション         | 15800 |    2
           3 | メカニカルキーボード K1        | 24800 |    1
           3 | テンキーレスキーボード T3      | 12800 |    2
           4 | ゲーミングマウス G5            |  9800 |    1
           4 | トラックボール TB              |  7980 |    2
           5 | Lightning - usb-c 変換ケーブル |  1980 |    1
           5 | USB-C ケーブル 2m              |  1580 |    2
           7 | PostgreSQL 徹底解説            |  4800 |    1
           7 | Java 設計パターン              |  3800 |    2
           9 | 炭酸水 500ml 24本              |  2380 |    1
           9 | ミネラルウォーター 2L 6本      |  1080 |    2
(12 rows)
```

- カテゴリごとに価格の高い上位 2 商品です。`PARTITION BY category_id` で、カテゴリごとに順位を 1 から数えています。
- rank を使っているので、同じ価格の商品があれば、両方とも残ります。必ず N 件にしたいなら、row_number に並べ替えのキー（id など）を加えます。

## 5. 累計と移動平均（フレーム）

sum などを `OVER (ORDER BY ...)` で使うと、累計になります。計算に使う行の範囲をフレームといいます。ORDER BY を書いたときの既定のフレームは、「パーティションの先頭から現在の行まで、**さらに現在の行と ORDER BY の値が同じ行（ピア）まで**」です（公式ドキュメント「Window Functions」のチュートリアル）。

```sql
SELECT sold_on, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER (ORDER BY sold_on) AS 累計_既定,
       sum(quantity * unit_price) OVER (ORDER BY sold_on, id) AS 累計_idも使う
FROM sales
WHERE sold_on <= '2026-04-04'
ORDER BY sold_on, id;
```

実行結果:

```
  sold_on   | id | 金額 | 累計_既定 | 累計_idも使う 
------------+----+------+-----------+---------------
 2026-04-01 |  1 |  320 |       440 |           320
 2026-04-01 |  2 |  120 |       440 |           440
 2026-04-02 |  3 | 2040 |      2480 |          2480
 2026-04-03 |  4 |  780 |      3260 |          3260
 2026-04-04 |  5 |  650 |      4710 |          3910
 2026-04-04 |  6 |  800 |      4710 |          4710
(6 rows)
```

- 2026-04-01 の 2 行は、既定のフレームでは同じ累計（ピアの両方を含んだ合計）になっています。1 行ずつ積み上げたいなら、並べ替えのキーを加えて行の順序を 1 つに決めるか、フレームを ROWS で指定します（演習の Q7-3-21）。

フレームは、`ROWS BETWEEN 開始 AND 終了` のように指定できます。`ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` は「2 行前から現在の行まで」で、3 行の移動平均に使えます（公式ドキュメント「Value Expressions」の Window Function Calls）。

```sql
WITH daily AS (
    SELECT sold_on, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY sold_on
)
SELECT sold_on, 売上金額,
       round(avg(売上金額) OVER (ORDER BY sold_on ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)) AS 移動平均_3行
FROM daily
ORDER BY sold_on
LIMIT 6;
```

実行結果:

```
  sold_on   | 売上金額 | 移動平均_3行 
------------+----------+--------------
 2026-04-01 |      440 |          440
 2026-04-02 |     2040 |         1240
 2026-04-03 |      780 |         1087
 2026-04-04 |     1450 |         1423
 2026-04-05 |      260 |          830
 2026-04-06 |      440 |          717
(6 rows)
```

- 最初の 2 行は、前の行が足りないので、1 行・2 行の平均になっています。
- ROWS は「行の数」で範囲を決めます。売上のない日は行がないので、「3 行」は「3 日」とは限りません。日付の範囲で決めたいときは RANGE と interval を使えます（同上）。

## 6. 前後の行: lag / lead

- `lag(値)`: パーティションの中で 1 行前の行の値。前の行がなければ NULL
- `lead(値)`: 1 行後の行の値
- 2 つ目の引数で何行前（後）かを、3 つ目の引数で行がないときの値を指定できます（公式ドキュメント「Window Functions」）。

```sql
SELECT id, ordered_at,
       lag(ordered_at) OVER (ORDER BY ordered_at) AS 前回の注文日時
FROM orders
WHERE customer_id = 17
ORDER BY ordered_at;
```

実行結果:

```
 id |       ordered_at       |     前回の注文日時     
----+------------------------+------------------------
  3 | 2025-01-27 21:05:00+09 | (null)
  9 | 2025-03-29 16:40:00+09 | 2025-01-27 21:05:00+09
 17 | 2025-06-17 12:00:00+09 | 2025-03-29 16:40:00+09
 24 | 2025-09-27 20:45:00+09 | 2025-06-17 12:00:00+09
 34 | 2025-12-20 10:30:00+09 | 2025-09-27 20:45:00+09
 43 | 2026-03-01 08:40:00+09 | 2025-12-20 10:30:00+09
 51 | 2026-05-09 19:45:00+09 | 2026-03-01 08:40:00+09
 60 | 2026-06-29 10:15:00+09 | 2026-05-09 19:45:00+09
(8 rows)
```

- 3-4 の Q3-4-25（相関サブクエリ）と同じ結果を、ウィンドウ関数で書いています。

### first_value / last_value の落とし穴

first_value・last_value は、フレームの最初・最後の行の値を返します。既定のフレームは「先頭から現在の行（とそのピア）まで」なので、last_value は多くの場合、現在の行の値になってしまいます（公式ドキュメント「Window Functions」）。演習の Q7-3-22 で確かめます。

## 7. WINDOW 句と ntile

同じ OVER の指定を何度も書くときは、WINDOW 句で名前を付けて使い回せます（公式ドキュメント「Window Functions」のチュートリアル）。

```sql
SELECT name, price,
       rank() OVER w AS 順位,
       ntile(3) OVER w AS グループ
FROM products
WHERE category_id = 7
WINDOW w AS (ORDER BY price DESC)
ORDER BY price DESC;
```

実行結果:

```
           name           | price | 順位 | グループ 
--------------------------+-------+------+----------
 PostgreSQL 徹底解説      |  4800 |    1 |        1
 Java 設計パターン        |  3800 |    2 |        1
 Web API 設計             |  3500 |    3 |        1
 SQL 実践入門             |  3200 |    4 |        2
 アルゴリズム図鑑         |  2980 |    5 |        2
 snake_case で書く Python |  2800 |    6 |        3
 Docker 入門 旧版         |  2600 |    7 |        3
(7 rows)
```

- `ntile(3)` は、パーティションの行をできるだけ均等に 3 つのグループに分け、1〜3 の番号を付けます（公式ドキュメント「Window Functions」）。

## まとめ

- ウィンドウ関数は `関数 OVER (...)`。行をまとめずに、関係する行を使って計算する
- PARTITION BY で計算の単位を、ORDER BY で順序を決める。ウィンドウの ORDER BY は結果の並び順を決めない
- row_number は同順位でも別の番号、rank は飛ばす、dense_rank は飛ばさない
- ウィンドウ関数は WHERE に書けない。順位で絞るなら CTE かサブクエリ
- 既定のフレームは「先頭から現在の行のピアまで」。同じ値の行が同じ累計になる。last_value が期待どおりにならない
- lag / lead で前後の行の値。自己結合や相関サブクエリより簡単に書ける

## 参照した公式ドキュメント

- Window Functions（チュートリアル: 集約関数との違い、PARTITION BY と ORDER BY、既定のフレーム、書ける場所、WINDOW 句）
  https://www.postgresql.org/docs/18/tutorial-window.html
- Window Functions（関数の一覧: row_number・rank・dense_rank・ntile・lag・lead・first_value・last_value、フレームの注意）
  https://www.postgresql.org/docs/18/functions-window.html
- Value Expressions の Window Function Calls（フレームの指定: ROWS・RANGE・GROUPS、PRECEDING・CURRENT ROW）
  https://www.postgresql.org/docs/18/sql-expressions.html#SYNTAX-WINDOW-FUNCTIONS
