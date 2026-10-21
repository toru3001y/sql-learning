# 2-1 集約関数と NULL の扱い

## 学習目標

- `count` / `sum` / `avg` / `min` / `max` を使って、複数の行から 1 つの値を求められる
- `count(*)` と `count(式)` の違いを説明できる
- 集約関数が NULL を無視することを踏まえて、結果を正しく読める
- 対象が 0 件のときに `count` 以外が NULL を返すことを知り、`COALESCE` で補える
- `FILTER` 句で、条件ごとの集計を 1 行にまとめられる

この章から、集計の練習用のテーブル `sales`（店舗の売上）も使います。テーブルの一覧は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. 集約関数

集約関数は、複数の行から 1 つの結果を計算する関数です。GROUP BY（2-2）を書かずに使うと、テーブル全体（WHERE で絞った場合は、残った行全体）が 1 つのグループになり、結果は 1 行になります（公式ドキュメント「SELECT」の GROUP BY 句の説明）。

```sql
SELECT count(*) AS 件数,
       sum(quantity) AS 数量の合計,
       min(sold_on) AS 最初の売上日,
       max(sold_on) AS 最後の売上日
FROM sales;
```

実行結果:

```
 件数 | 数量の合計 | 最初の売上日 | 最後の売上日 
------+------------+--------------+--------------
  120 |        245 | 2026-04-01   | 2026-06-30
(1 row)
```

主な集約関数は次のとおりです（公式ドキュメント「Aggregate Functions」）。

| 関数 | 求めるもの | 結果の型 |
|---|---|---|
| `count(*)` | 行数 | bigint |
| `count(式)` | 式が NULL でない行の数 | bigint |
| `sum(式)` | 合計 | integer の合計は bigint、bigint の合計は numeric |
| `avg(式)` | 平均 | integer・bigint・numeric の平均は numeric |
| `min(式)` / `max(式)` | 最小・最大 | 入力と同じ型 |

- `min` / `max` は、数値だけでなく、文字列や日付・時刻にも使えます（公式ドキュメント「Aggregate Functions」）。
- 集約関数の引数には、列だけでなく式も書けます。売上金額（値引き前）の合計は、`sum(quantity * unit_price)` で求められます。

```sql
SELECT sum(quantity * unit_price) AS 売上金額の合計
FROM sales;
```

実行結果:

```
 売上金額の合計 
----------------
         132396
(1 row)
```

WHERE と組み合わせると、残った行だけが集計の対象になります。

```sql
SELECT count(*) AS 件数,
       sum(quantity * unit_price) AS 売上金額の合計
FROM sales
WHERE store = '渋谷店';
```

実行結果:

```
 件数 | 売上金額の合計 
------+----------------
   35 |          36678
(1 row)
```

## 2. count(*) と count(式)

- `count(*)` は、入力の行数を数えます。
- `count(式)` は、式が NULL **でない**行の数を数えます。

```sql
SELECT count(*) AS 全体の行数,
       count(staff) AS 担当者がいる行数,
       count(discount) AS 値引きの記録がある行数
FROM sales;
```

実行結果:

```
 全体の行数 | 担当者がいる行数 | 値引きの記録がある行数 
------------+------------------+------------------------
        120 |               82 |                     50
(1 row)
```

- staff は、オンラインの売上では NULL です。そのため `count(staff)` は、オンライン以外の行数になります。
- 「NULL の行数」は、`count(*) - count(列)` で求められます。

## 3. 集約関数は NULL を無視する

`count(*)` 以外の集約関数は、入力の NULL を無視します（公式ドキュメント「Aggregate Functions」）。`sum` や `avg` でも同じです。

```sql
SELECT sum(discount) AS 値引きの合計,
       avg(discount) AS 値引きの平均,
       avg(COALESCE(discount, 0)) AS 記録なしを0とした平均
FROM sales;
```

実行結果:

```
 値引きの合計 |     値引きの平均     | 記録なしを0とした平均 
--------------+----------------------+-----------------------
         5350 | 107.0000000000000000 |   44.5833333333333333
(1 row)
```

- `avg(discount)` は、discount が NULL でない 50 行だけの平均です（5350 ÷ 50 = 107）。
- NULL を 0 として 120 行で平均したい場合は、`COALESCE` で 0 に置き換えてから集約します（5350 ÷ 120）。
- どちらが正しいかは、NULL をどういう意味で入れたかによって決まります。SQL が自動では判断してくれません。

### 式の途中に NULL があると、その行が丸ごと消える

`quantity * unit_price - discount` は、discount が NULL の行では式全体が NULL になります（1-3）。`sum` は NULL を無視するので、その行の金額がまるごと合計から抜け落ちます。

```sql
SELECT sum(quantity * unit_price - discount) AS 間違った合計,
       sum(quantity * unit_price - COALESCE(discount, 0)) AS 正しい合計
FROM sales;
```

実行結果:

```
 間違った合計 | 正しい合計 
--------------+------------
        61314 |     127046
(1 row)
```

- エラーにはならず、それらしい数値が返るので、気付きにくい誤りです。

## 4. 結果の型

`avg` の結果は、integer の列でも numeric になります。そのため、小数点以下が表示されます。

```sql
SELECT avg(unit_price) AS 平均単価,
       round(avg(unit_price)) AS 四捨五入,
       round(avg(unit_price), 1) AS 小数第1位まで
FROM sales;
```

実行結果:

```
       平均単価       | 四捨五入 | 小数第1位まで 
----------------------+----------+---------------
 721.2166666666666667 |      721 |         721.2
(1 row)
```

- 一方で、`sum(integer) / count(*)` は bigint どうしの割り算なので、小数点以下が切り捨てられます（1-5）。平均を自分で計算するときは注意してください（演習の Q2-1-23）。

## 5. 対象が 0 件のとき

対象の行が 0 件のときは、`count` は 0 を返します。それ以外の集約関数は NULL を返します。`sum` も 0 ではなく NULL です（公式ドキュメント「Aggregate Functions」）。

```sql
SELECT count(*) AS 件数,
       sum(quantity) AS 数量の合計,
       max(sold_on) AS 最後の売上日
FROM sales
WHERE store = '新宿店';
```

実行結果:

```
 件数 | 数量の合計 | 最後の売上日 
------+------------+--------------
    0 |     (null) | (null)
(1 row)
```

- 0 件でも、結果は 1 行返ります（行が 0 件になるのではありません）。
- 合計を 0 と表示したい場合は、`COALESCE(sum(quantity), 0)` のように書きます。

```sql
SELECT COALESCE(sum(quantity), 0) AS 数量の合計
FROM sales
WHERE store = '新宿店';
```

実行結果:

```
 数量の合計 
------------
          0
(1 row)
```

## 6. FILTER 句

集約関数の後ろに `FILTER (WHERE 条件)` を付けると、条件が true の行だけがその集約関数に渡されます（公式ドキュメント「Aggregate Expressions」）。

```sql
SELECT count(*) AS 全体,
       count(*) FILTER (WHERE payment = 'cash') AS 現金,
       count(*) FILTER (WHERE payment = 'card') AS カード,
       count(*) FILTER (WHERE payment = 'qr') AS "QR"
FROM sales;
```

実行結果:

```
 全体 | 現金 | カード | QR 
------+------+--------+----
  120 |   33 |     64 | 23
(1 row)
```

- WHERE は、すべての集約関数の入力の行を絞ります。FILTER は、その集約関数の入力だけを絞ります（公式ドキュメントのチュートリアル「Aggregate Functions」）。
- そのため、「全体」と「条件ごとの件数」を 1 行に並べられます。WHERE では、全体の件数と同時には出せません。
- FILTER が標準 SQL の機能か、PostgreSQL の拡張かは、PostgreSQL 18 のドキュメントの SQL 標準への対応状況の一覧では確認できませんでした【未確認】。

### CASE を使った書き方

FILTER を使わず、CASE で同じ結果を出すこともできます（1-7）。

```sql
SELECT count(*) AS 全体,
       count(CASE WHEN payment = 'cash' THEN 1 END) AS 現金,
       sum(CASE WHEN payment = 'card' THEN 1 ELSE 0 END) AS カード
FROM sales;
```

実行結果:

```
 全体 | 現金 | カード 
------+------+--------
  120 |   33 |     64
(1 row)
```

- `count(CASE WHEN 条件 THEN 1 END)`: 条件に合わない行は、ELSE がないので NULL になり、count で数えられません。
- `sum(CASE WHEN 条件 THEN 1 ELSE 0 END)`: 条件に合う行を 1、合わない行を 0 として足します。

## 7. 集約関数と普通の列は並べて書けない

集約関数を使うと、結果は 1 行になります。そこに普通の列を並べると、どの行の値を表示すればよいか決まらないので、エラーになります（公式ドキュメント「SELECT」の GROUP BY 句の説明）。

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額の合計
FROM sales;
```

実行結果:

```
ERROR:  column "sales.store" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT store, sum(quantity * unit_price) AS 売上金額の合計
               ^
```

- 店舗ごとの合計を出したい場合は、GROUP BY を使います。次の 2-2 で扱います。

## まとめ

- 集約関数は、複数の行から 1 つの値を求める。GROUP BY がなければ、結果は 1 行
- `count(*)` は行数、`count(式)` は NULL でない行の数
- `count(*)` 以外の集約関数は NULL を無視する。平均の分母が変わる、式が NULL になった行が合計から抜ける、といった結果になる
- `avg` の結果は numeric。`sum / count` を自分で書くと、整数の割り算になることがある
- 0 件のとき、`count` は 0、ほかは NULL。必要なら `COALESCE` で補う
- `FILTER (WHERE 条件)` で、集約関数ごとに入力の行を絞れる

## 参照した公式ドキュメント

- Aggregate Functions（主な集約関数と結果の型、NULL を無視すること、0 件のときに NULL を返すこと）
  https://www.postgresql.org/docs/18/functions-aggregate.html
- Aggregate Expressions（`count(*)` と `count(式)`、FILTER 句、集約関数を書ける場所）
  https://www.postgresql.org/docs/18/sql-expressions.html#SYNTAX-AGGREGATES
- Aggregate Functions（チュートリアル。WHERE と FILTER の違い）
  https://www.postgresql.org/docs/18/tutorial-agg.html
- SELECT（GROUP BY がない場合は全体が 1 つのグループになること、グループ化していない列を参照できないこと）
  https://www.postgresql.org/docs/18/sql-select.html
- Supported Features / Unsupported Features（SQL 標準への対応状況の一覧。FILTER の記載を探したが見つからなかった）
  https://www.postgresql.org/docs/18/features-sql-standard.html
  https://www.postgresql.org/docs/18/unsupported-features-sql-standard.html
