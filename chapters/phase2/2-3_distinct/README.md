# 2-3 DISTINCT

## 学習目標

- SELECT DISTINCT で、結果の重複した行を除ける
- DISTINCT が「行全体」の重複を除くことを説明できる
- `count(DISTINCT 式)` で、値の種類の数を数えられる
- DISTINCT ON（PostgreSQL 拡張）と ORDER BY を組み合わせて、グループごとに 1 行を取り出せる
- DISTINCT ON の結果が決まらない場合に気付き、ORDER BY で決められる

テーブルの一覧は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. SELECT DISTINCT

SELECT の直後に DISTINCT を書くと、結果から重複した行を除きます。重複した行のうち、1 行だけが残ります（公式ドキュメント「SELECT」の DISTINCT 句の説明）。

```sql
SELECT DISTINCT store
FROM sales
ORDER BY store;
```

実行結果:

```
   store    
------------
 オンライン
 博多店
 梅田店
 渋谷店
(4 rows)
```

- DISTINCT を書かなければ、120 行がすべて出ます。何も書かないときの動作は `SELECT ALL` と同じです。

## 2. DISTINCT は行全体に効く

SELECT に複数の列を書くと、DISTINCT は**すべての列の値の組み合わせ**が同じ行を重複とみなします。少なくとも 1 つの列の値が違えば、別の行です（公式ドキュメント「Queries」の DISTINCT の節）。

```sql
SELECT DISTINCT store, payment
FROM sales
ORDER BY store, payment;
```

実行結果:

```
   store    | payment 
------------+---------
 オンライン | card
 オンライン | cash
 オンライン | qr
 博多店     | card
 博多店     | cash
 博多店     | qr
 梅田店     | card
 梅田店     | cash
 梅田店     | qr
 渋谷店     | card
 渋谷店     | cash
 渋谷店     | qr
(12 rows)
```

- DISTINCT は、最初の列だけに効くのではありません。`SELECT DISTINCT store, payment` は、store と payment の組み合わせの重複を除きます。
- `SELECT DISTINCT (store), payment` のように括弧を付けても、意味は同じです（演習の Q2-3-15）。

## 3. DISTINCT と NULL

DISTINCT で重複かどうかを比べるときは、NULL どうしは等しいとみなされます（公式ドキュメント「Queries」の DISTINCT の節）。

```sql
SELECT DISTINCT staff
FROM sales
ORDER BY staff;
```

実行結果:

```
 staff  
--------
 上田
 岡本
 工藤
 石川
 菊地
 青木
 (null)
(7 rows)
```

- staff が NULL の 38 行は、1 行にまとまっています。
- `=` で比べると NULL どうしは等しくなりません（1-3）が、DISTINCT では等しいとみなします。

## 4. DISTINCT と GROUP BY

集約関数を使わない GROUP BY は、DISTINCT と同じ結果になります。

```sql
SELECT store, payment
FROM sales
GROUP BY store, payment
ORDER BY store, payment;
```

実行結果:

```
   store    | payment 
------------+---------
 オンライン | card
 オンライン | cash
 オンライン | qr
 博多店     | card
 博多店     | cash
 博多店     | qr
 梅田店     | card
 梅田店     | cash
 梅田店     | qr
 渋谷店     | card
 渋谷店     | cash
 渋谷店     | qr
(12 rows)
```

- 2 節の結果と同じ 12 行です。
- 件数などを一緒に出したいなら GROUP BY、値の一覧だけがほしいなら DISTINCT、と使い分けると、読む人に意図が伝わりやすくなります。

## 5. count(DISTINCT 式)

集約関数の引数の前に DISTINCT を書くと、重複を除いた値ごとに 1 回だけ集約します。`count(DISTINCT 式)` は、NULL でない値の種類の数になります（公式ドキュメント「Aggregate Expressions」）。

```sql
SELECT count(*) AS 行数,
       count(DISTINCT sold_on) AS 売上のあった日数,
       count(DISTINCT staff) AS 担当者の人数
FROM sales;
```

実行結果:

```
 行数 | 売上のあった日数 | 担当者の人数 
------+------------------+--------------
  120 |               64 |            6
(1 row)
```

- 担当者の人数は 6 です。NULL は数えられないので、3 節の DISTINCT の結果（7 行）とは数が合いません。

GROUP BY と組み合わせると、グループごとの種類の数になります。

```sql
SELECT store, count(DISTINCT item) AS 品名の種類
FROM sales
GROUP BY store
ORDER BY store;
```

実行結果:

```
   store    | 品名の種類 
------------+------------
 オンライン |         13
 博多店     |          8
 梅田店     |         13
 渋谷店     |         12
(4 rows)
```

### string_agg と DISTINCT

string_agg にも DISTINCT を付けられます。DISTINCT と ORDER BY を一緒に使うときは、ORDER BY に書けるのは DISTINCT の対象の列だけです（公式ドキュメント「Aggregate Expressions」）。

```sql
SELECT store, string_agg(DISTINCT staff, '、' ORDER BY staff) AS 担当者
FROM sales
GROUP BY store
ORDER BY store;
```

実行結果:

```
   store    |      担当者      
------------+------------------
 オンライン | (null)
 博多店     | 工藤
 梅田店     | 岡本、菊地
 渋谷店     | 上田、石川、青木
(4 rows)
```

- オンラインは、staff がすべて NULL です。string_agg は NULL を無視するので、入力が 0 行と同じになり、結果は NULL です（2-1）。

## 6. DISTINCT ON（PostgreSQL 拡張）

`SELECT DISTINCT ON (式, ...)` は、式の値が同じ行の集まりごとに、**最初の 1 行だけ**を残します（公式ドキュメント「SELECT」の DISTINCT 句の説明）。DISTINCT ON は SQL 標準にはない、PostgreSQL の拡張です（公式ドキュメント「Queries」の DISTINCT の節）。

「最初の 1 行」は ORDER BY で決めます。顧客ごとの最新の注文は、次のように書きます。

```sql
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at, status
FROM orders
ORDER BY customer_id, ordered_at DESC
LIMIT 5;
```

実行結果:

```
 customer_id | id |       ordered_at       |  status   
-------------+----+------------------------+-----------
           1 | 50 | 2026-05-02 11:20:00+09 | shipped
           2 | 55 | 2026-06-01 12:05:00+09 | pending
           3 | 46 | 2026-04-03 10:25:00+09 | delivered
           4 | 54 | 2026-05-30 15:00:00+09 | pending
           5 | 48 | 2026-04-18 21:10:00+09 | shipped
(5 rows)
```

- `ORDER BY customer_id, ordered_at DESC` で、顧客ごとに新しい注文が先頭になるように並べ、DISTINCT ON で顧客ごとの先頭の 1 行だけを残しています。
- 上の結果は、`LIMIT 5` で先頭の 5 顧客だけを表示しています。

DISTINCT ON を使うときの決まりは次のとおりです（公式ドキュメント「SELECT」の DISTINCT 句の説明）。

- DISTINCT ON の式は、ORDER BY の**先頭**の式と一致していなければなりません。一致しないとエラーになります（演習の Q2-3-12）。
- ORDER BY がなければ、どの行が「最初の 1 行」になるかは予測できません。
- ORDER BY で順序が決まらない行どうし（同じ日時の注文など）のどちらが残るかも、予測できません。順序が 1 つに決まるだけの列を ORDER BY に書く必要があります（公式ドキュメント「Queries」の DISTINCT の節。演習の Q2-3-14）。

公式ドキュメントでは、結果が決まらなくなることがあるため、DISTINCT ON は悪いスタイルとみなされることもある、と書かれています。それでも、GROUP BY とサブクエリで同じことを書くより便利なことが多い、とも書かれています（「Queries」の DISTINCT の節）。

## 7. SELECT DISTINCT と ORDER BY

SELECT DISTINCT を使うときは、ORDER BY に SELECT にない列を書くとエラーになります。

```sql
SELECT DISTINCT prefecture
FROM customers
ORDER BY registered_at;
```

実行結果:

```
ERROR:  for SELECT DISTINCT, ORDER BY expressions must appear in select list
LINE 3: ORDER BY registered_at;
                 ^
```

- DISTINCT で 1 行にまとめられた都道府県には、registered_at の値が複数あります（東京都には 6 人の顧客がいる）。どの値で並べるかが決まらないので、エラーになります。
- この制約は、公式ドキュメントでは見つけられなかったので、上の実行結果を根拠にしています。

## まとめ

- `SELECT DISTINCT` は、行全体（SELECT に書いたすべての列の組み合わせ）の重複を除く
- DISTINCT では、NULL どうしは等しいとみなされる
- 集約関数を使わない GROUP BY は、DISTINCT と同じ結果になる
- `count(DISTINCT 式)` は、NULL でない値の種類の数
- `DISTINCT ON (式)` は PostgreSQL の拡張。ORDER BY の先頭を同じ式にし、その後ろの並べ替えのキーで「残す 1 行」を決める。順序が決まらないと、残る行も決まらない
- SELECT DISTINCT では、ORDER BY に SELECT にない列を書けない

## 参照した公式ドキュメント

- SELECT（DISTINCT 句、DISTINCT ON と ORDER BY の関係）
  https://www.postgresql.org/docs/18/sql-select.html
- Queries: Select Lists の DISTINCT（NULL どうしは等しいとみなすこと、DISTINCT ON は SQL 標準にないこと、DISTINCT ON は ORDER BY の後に処理されること）
  https://www.postgresql.org/docs/18/queries-select-lists.html#QUERIES-DISTINCT
- Aggregate Expressions（`count(DISTINCT 式)`、DISTINCT と ORDER BY を一緒に使うときの制約）
  https://www.postgresql.org/docs/18/sql-expressions.html#SYNTAX-AGGREGATES
