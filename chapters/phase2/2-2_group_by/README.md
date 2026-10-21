# 2-2 GROUP BY / HAVING

## 学習目標

- GROUP BY で、グループごとに集約関数を計算できる
- GROUP BY を使ったときに SELECT に書ける列を説明できる
- 複数の列や式（月など）でグループ化できる
- HAVING で、集約した結果を条件にしてグループを絞り込める
- WHERE と HAVING を使い分けられる

テーブルの一覧は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. GROUP BY の基本

GROUP BY は、指定した列の値が同じ行を 1 つのグループにまとめます。集約関数は、グループごとに計算されます（公式ドキュメント「SELECT」の GROUP BY 句の説明）。

```sql
SELECT store, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY store;
```

実行結果:

```
   store    | 件数 | 売上金額 
------------+------+----------
 オンライン |   38 |    43374
 博多店     |   16 |    14950
 梅田店     |   31 |    37394
 渋谷店     |   35 |    36678
(4 rows)
```

- 2-1 では、GROUP BY を書かずに集約関数を使い、テーブル全体を 1 つのグループにしていました。GROUP BY を書くと、store の値ごとに 1 行ずつ結果が出ます。

## 2. SELECT に書けるもの

GROUP BY を使うと、SELECT に書けるのは次のものだけになります（公式ドキュメント「SELECT」の GROUP BY 句の説明）。

- GROUP BY に書いた列（または式）
- 集約関数
- それらを組み合わせた式

グループ化していない列をそのまま書くと、エラーになります。1 つのグループに複数の行があり、どの行の値を出せばよいか決まらないからです。

```sql
SELECT store, staff, count(*) AS 件数
FROM sales
GROUP BY store;
```

実行結果:

```
ERROR:  column "sales.staff" must appear in the GROUP BY clause or be used in an aggregate function
LINE 1: SELECT store, staff, count(*) AS 件数
                      ^
```

### 例外: 主キーでグループ化したとき

グループ化した列がテーブルの主キーなら、そのテーブルのほかの列も SELECT に書けます。主キーが決まればほかの列の値も 1 つに決まる（関数従属）からです（公式ドキュメント「SELECT」の GROUP BY 句の説明）。

```sql
SELECT id, name, price
FROM products
GROUP BY id
ORDER BY id
LIMIT 3;
```

実行結果:

```
 id |           name            | price 
----+---------------------------+-------
  1 | メカニカルキーボード K1   | 24800
  2 | 静音キーボード S2         |  9800
  3 | テンキーレスキーボード T3 | 12800
(3 rows)
```

- この性質は、JOIN と組み合わせたとき（3-1 以降）に役立ちます。
- PostgreSQL がこの関係を認めるのは、GROUP BY に主キーが含まれる場合だけです。SQL 標準では、ほかにも認めるべき場合が定められています（公式ドキュメント「SELECT」の Compatibility）。

## 3. 複数の列でグループ化する

GROUP BY に複数の列を書くと、すべての列の値が同じ行が 1 つのグループになります。

```sql
SELECT store, category, count(*) AS 件数
FROM sales
GROUP BY store, category
ORDER BY store, category;
```

実行結果:

```
   store    | category | 件数 
------------+----------+------
 オンライン | 書籍     |    6
 オンライン | 雑貨     |    9
 オンライン | 食品     |    7
 オンライン | 飲料     |   16
 博多店     | 雑貨     |    3
 博多店     | 食品     |    9
 博多店     | 飲料     |    4
 梅田店     | 書籍     |    6
 梅田店     | 雑貨     |    4
 梅田店     | 食品     |   10
 梅田店     | 飲料     |   11
 渋谷店     | 書籍     |    2
 渋谷店     | 雑貨     |    8
 渋谷店     | 食品     |   17
 渋谷店     | 飲料     |    8
(15 rows)
```

- 博多店には書籍の売上がないので、「博多店・書籍」の行は出ません。GROUP BY が作るのは、データが存在する組み合わせのグループだけです。件数 0 の行が自動で補われることはありません。

## 4. 式でグループ化する

GROUP BY には、列だけでなく式も書けます（公式ドキュメント「Queries」の GROUP BY の節）。

- 同じ節には、「厳密な SQL では、GROUP BY に書けるのは元のテーブルの列だけ。PostgreSQL は、SELECT に書いた列でもグループ化できるように拡張している」とあります。SELECT に書いた列（別名）でのグループ化は 2-4 で扱います。
- 式でのグループ化が SQL 標準で認められているかどうかは、この節の記述からは読み取れませんでした【未確認】。

月ごとの集計では、`date_trunc` で日付を月の初日に切り詰めてからグループ化します（1-6）。

```sql
SELECT date_trunc('month', ordered_at) AS 月, count(*) AS 注文件数
FROM orders
GROUP BY date_trunc('month', ordered_at)
ORDER BY date_trunc('month', ordered_at)
LIMIT 10;
```

実行結果:

```
           月           | 注文件数 
------------------------+----------
 2025-01-01 00:00:00+09 |        3
 2025-02-01 00:00:00+09 |        3
 2025-03-01 00:00:00+09 |        3
 2025-04-01 00:00:00+09 |        3
 2025-05-01 00:00:00+09 |        3
 2025-06-01 00:00:00+09 |        3
 2025-07-01 00:00:00+09 |        3
 2025-09-01 00:00:00+09 |        3
 2025-10-01 00:00:00+09 |        4
 2025-11-01 00:00:00+09 |        3
(10 rows)
```

- 注文のない 2025 年 8 月の行は出ません（3 節と同じ理由）。
- SELECT と GROUP BY に同じ式を 2 回書いています。GROUP BY に別名を書く書き方は、2-4 で扱います。

## 5. NULL のグループ

グループ化した列が NULL の行は、1 つのグループにまとまります。

```sql
SELECT staff, count(*) AS 件数
FROM sales
GROUP BY staff
ORDER BY staff;
```

実行結果:

```
 staff  | 件数 
--------+------
 上田   |   15
 岡本   |   15
 工藤   |   16
 石川   |   10
 菊地   |   16
 青木   |   10
 (null) |   38
(7 rows)
```

- staff が NULL（オンライン）の 38 行が、1 つのグループになっています。
- `=` で比べると NULL どうしは等しくなりません（1-3）が、GROUP BY では NULL がまとめて 1 つのグループになります。この扱いは、公式ドキュメントでは明記を見つけられなかったので、上の実行結果を根拠にしています。
- NULL のグループが要らなければ、WHERE で `staff IS NOT NULL` を指定して除きます。

## 6. ORDER BY と組み合わせる

GROUP BY を書いても、結果の並び順は決まりません。ORDER BY がないとき、行はシステムがいちばん速く作れる順に返されます（公式ドキュメント「SELECT」の説明）。並び順が必要なら、ORDER BY を書きます。

ORDER BY には、集約関数も書けます。

```sql
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY category
ORDER BY sum(quantity) DESC;
```

実行結果:

```
 category | 数量 
----------+------
 飲料     |   94
 食品     |   91
 雑貨     |   33
 書籍     |   27
(4 rows)
```

## 7. HAVING

HAVING は、グループ化した後の**グループ**を、条件で絞り込みます（公式ドキュメント「SELECT」の HAVING 句の説明）。集約関数を条件に使えます。

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING count(*) >= 5
ORDER BY customer_id;
```

実行結果:

```
 customer_id | 注文回数 
-------------+----------
           1 |        6
           2 |        5
           8 |        5
          12 |        6
          17 |        8
(5 rows)
```

- WHERE には、集約関数を書けません。WHERE は集約関数を計算する前に評価されるからです（公式ドキュメント「Aggregate Expressions」）。

## 8. WHERE と HAVING の使い分け

- WHERE は、グループを作る**前**に、入力の行を絞ります。どの行が集約関数に入るかを決めます。
- HAVING は、グループを作って集約関数を計算した**後**に、グループを絞ります（公式ドキュメントのチュートリアル「Aggregate Functions」）。

```sql
SELECT customer_id, count(*) AS キャンセル以外の注文回数
FROM orders
WHERE status <> 'cancelled'
GROUP BY customer_id
HAVING count(*) >= 5
ORDER BY customer_id;
```

実行結果:

```
 customer_id | キャンセル以外の注文回数 
-------------+--------------------------
           1 |                        5
           2 |                        5
          12 |                        5
          17 |                        7
(4 rows)
```

- WHERE でキャンセルの注文を除いてから数え、HAVING で 5 回以上の顧客に絞っています。7 節の結果と比べると、キャンセルの分だけ回数が減り、5 回に届かなくなった顧客が消えています。
- 集約関数を使わない条件は、WHERE に書けば HAVING に書くより効率的です。WHERE で除いた行については、グループ化も集約の計算もしなくて済むからです（公式ドキュメントのチュートリアル「Aggregate Functions」）。

## 9. string_agg（値をつなげる）

`string_agg(値, 区切り文字)` は、グループ内の文字列を区切り文字でつないで 1 つの文字列にします（公式ドキュメント「Aggregate Functions」）。

```sql
SELECT prefecture, count(*) AS 人数, string_agg(name, '、' ORDER BY id) AS 顧客
FROM customers
GROUP BY prefecture
ORDER BY count(*) DESC, prefecture;
```

実行結果:

```
 prefecture | 人数 |                               顧客                               
------------+------+------------------------------------------------------------------
 東京都     |    6 | 山田 太郎、鈴木 花子、伊藤 さくら、山本 真理、佐藤 健、清水 悠斗
 大阪府     |    4 | 佐藤 健、中村 由美、加藤 愛、林 結衣
 神奈川県   |    3 | 高橋 美咲、吉田 拓海、森 美月
 愛知県     |    2 | 田中 一郎、松本 蓮
 福岡県     |    2 | 渡辺 翔、木村 修
 京都府     |    1 | 井上 陽菜
 北海道     |    1 | 小林 大輔
 沖縄県     |    1 | 池田 誠
(8 rows)
```

- つなぐ順序は、指定しなければ決まりません。集約関数の引数の最後に `ORDER BY` を書くと、順序を指定できます（公式ドキュメント「Aggregate Functions」）。
- SQL 標準で同じ役割を持つ `LISTAGG` は、PostgreSQL 18 ではサポートされていません（公式ドキュメント「Unsupported Features」の T625）。

## まとめ

- GROUP BY は、値が同じ行をグループにまとめ、集約関数をグループごとに計算する
- SELECT に書けるのは、グループ化した列、集約関数、それらの式。主キーでグループ化した場合は、そのテーブルのほかの列も書ける
- データが存在しない組み合わせ（月など）の行は出ない
- NULL の行は、1 つのグループにまとまる
- 並び順が必要なら ORDER BY を書く
- WHERE はグループ化の前に行を、HAVING はグループ化の後にグループを絞る。集約関数を使わない条件は WHERE に書く

## 参照した公式ドキュメント

- SELECT（処理の順序、GROUP BY 句・HAVING 句、関数従属、ORDER BY がないときの順序、Compatibility）
  https://www.postgresql.org/docs/18/sql-select.html
- Queries: Table Expressions（GROUP BY と HAVING。式でグループ化できるのは PostgreSQL の拡張であること）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-GROUP
- Aggregate Expressions（集約関数は WHERE に書けないこと）
  https://www.postgresql.org/docs/18/sql-expressions.html#SYNTAX-AGGREGATES
- Aggregate Functions（チュートリアル。WHERE と HAVING の違い、WHERE に書く方が効率的なこと）
  https://www.postgresql.org/docs/18/tutorial-agg.html
- Aggregate Functions（string_agg、入力の順序の指定）
  https://www.postgresql.org/docs/18/functions-aggregate.html
- Date/Time Functions and Operators（date_trunc、EXTRACT の isodow。解答で使用）
  https://www.postgresql.org/docs/18/functions-datetime.html
- Data Type Formatting Functions（to_char の YYYY・MM・ID。解答で使用）
  https://www.postgresql.org/docs/18/functions-formatting.html
- Unsupported Features（T625 LISTAGG）
  https://www.postgresql.org/docs/18/unsupported-features-sql-standard.html
