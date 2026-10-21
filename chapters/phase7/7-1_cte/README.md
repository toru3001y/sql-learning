# 7-1 CTE（WITH 句）

## 学習目標

- WITH 句（CTE）で、複雑な問い合わせを名前の付いた段階に分けて書ける
- 複数の CTE を並べ、前の CTE の結果を後の CTE で使える
- 同じ CTE を 2 回参照して、サブクエリの重複をなくせる
- データを変更する文を WITH に書き、RETURNING の結果を使える
- CTE が評価される回数と、MATERIALIZED の意味を説明できる

テーブルの一覧は [サンプルのテーブル](../../sample-tables.md) を参照してください。データを変更する例は、4-1 の「この Phase の進め方」と同じく、`BEGIN;` 〜 `ROLLBACK;` の中で試します。

## 1. WITH 句の基本

```sql
WITH 名前 AS (
    SELECT ...
)
SELECT ... FROM 名前 ...;
```

WITH 句に書いた問い合わせ（CTE: Common Table Expression）は、その SQL の中だけで使える一時的なテーブルのように、名前で参照できます（公式ドキュメント「SELECT」の WITH Clause）。

```sql
WITH order_totals AS (
    SELECT order_id, sum(quantity * unit_price) AS 合計金額
    FROM order_items
    GROUP BY order_id
)
SELECT order_id, 合計金額
FROM order_totals
WHERE 合計金額 >= 40000
ORDER BY 合計金額 DESC;
```

実行結果:

```
 order_id | 合計金額 
----------+----------
       32 |    61440
       36 |    44180
       22 |    43580
(3 rows)
```

- 3-4 の FROM 句のサブクエリと同じことを、「注文ごとの合計金額を求める」段階と「絞り込む」段階に分けて、上から順に読める形で書いています。
- 公式ドキュメントでも、WITH の SELECT の基本的な価値は、複雑な問い合わせを単純な部分に分けることだとされています（「WITH Queries」）。

## 2. 複数の CTE

CTE はカンマで区切って複数書けます。後の CTE では、それより**前に**書いた CTE を参照できます（公式ドキュメント「SELECT」の WITH Clause）。

```sql
WITH order_totals AS (
    SELECT o.customer_id, o.id AS order_id, sum(oi.quantity * oi.unit_price) AS 合計金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.id
),
customer_totals AS (
    SELECT customer_id, count(*) AS 注文回数, sum(合計金額) AS 購入金額
    FROM order_totals
    GROUP BY customer_id
)
SELECT c.name, t.注文回数, t.購入金額
FROM customer_totals AS t
JOIN customers AS c ON c.id = t.customer_id
ORDER BY t.購入金額 DESC
LIMIT 5;
```

実行結果:

```
    name     | 注文回数 | 購入金額 
-------------+----------+----------
 林 結衣     |        7 |   174340
 山田 太郎   |        5 |   102040
 山本 真理   |        5 |    99560
 伊藤 さくら |        4 |    83440
 吉田 拓海   |        2 |    61700
(5 rows)
```

- order_totals（注文ごとの金額）→ customer_totals（顧客ごとの集計）→ 最後の SELECT（名前を付けて並べる）と、段階ごとに名前が付いています。
- 注文ごとに先に集計しているので、3-1 の Q3-1-21 のような「結合で件数が膨らむ」問題が起きません。

## 3. 同じ CTE を 2 回使う

3-4 の Q3-4-18 では、同じサブクエリを 2 回書いていました。CTE なら、1 回書いて 2 回参照できます。

```sql
WITH customer_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT customer_id, 購入金額
FROM customer_totals
WHERE 購入金額 > (SELECT avg(購入金額) FROM customer_totals)
ORDER BY 購入金額 DESC;
```

実行結果:

```
 customer_id | 購入金額 
-------------+----------
          17 |   174340
           1 |   102040
          12 |    99560
           6 |    83440
          11 |    61700
           2 |    61540
(6 rows)
```

- 3-4 の Q3-4-18 と同じ結果です。
- CTE は、通常、親の問い合わせの 1 回の実行につき 1 回だけ評価されます。何度参照しても、計算は 1 回です（公式ドキュメント「WITH Queries」の Common Table Expression Materialization）。

## 4. 列名の指定と、テーブル名との関係

- CTE の名前の後に `(列名, ...)` を書くと、CTE の列に名前を付けられます。省略すると、中の SELECT の列名になります（公式ドキュメント「SELECT」の WITH Clause）。
- CTE と同じ名前のテーブルがあると、その SQL の中では CTE が優先され、テーブルは隠されます（同上。演習の Q7-1-15）。混乱を避けるため、テーブルと同じ名前の CTE は付けないようにします。

```sql
WITH monthly (月, 件数) AS (
    SELECT date_trunc('month', ordered_at)::date, count(*)
    FROM orders
    GROUP BY 1
)
SELECT 月, 件数 FROM monthly WHERE 件数 >= 5 ORDER BY 月;
```

実行結果:

```
     月     | 件数 
------------+------
 2026-05-01 |    5
 2026-06-01 |    6
(2 rows)
```

## 5. MATERIALIZED と NOT MATERIALIZED

CTE が 1 回だけ参照され、SELECT で副作用がない場合、PostgreSQL は既定で CTE を親の問い合わせに組み込んで（展開して）、まとめて最適化します。2 回以上参照される CTE は、展開せずに 1 回だけ計算します（公式ドキュメント「WITH Queries」の Common Table Expression Materialization）。

- `WITH 名前 AS MATERIALIZED (...)` と書くと、展開せずに別に計算させます。`AS NOT MATERIALIZED` と書くと、展開させます（同上）。
- MATERIALIZED / NOT MATERIALIZED は PostgreSQL の拡張です（公式ドキュメント「SELECT」の Compatibility）。
- どちらを指定しても、結果は変わりません。変わるのは実行の方法（性能）です。実行計画の見方は Phase 8 で扱います。

## 6. データを変更する文を WITH に書く

WITH には、INSERT・UPDATE・DELETE も書けます。RETURNING を付けると、その結果を後の問い合わせで使えます（公式ドキュメント「WITH Queries」の Data-Modifying Statements in WITH）。

```sql
BEGIN;
CREATE TABLE work_deleted_items (
    order_id   bigint,
    line_no    integer,
    product_id bigint,
    quantity   integer
);
WITH deleted AS (
    DELETE FROM order_items
    WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled')
    RETURNING order_id, line_no, product_id, quantity
)
INSERT INTO work_deleted_items
SELECT * FROM deleted;
SELECT count(*) AS 退避した行, (SELECT count(*) FROM order_items) AS 残った明細 FROM work_deleted_items;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 17
 退避した行 | 残った明細 
------------+------------
         17 |        129
(1 row)

ROLLBACK
```

- キャンセルの注文の明細を削除し、削除した行をそのまま別のテーブルに入れています。1 つの文なので、「削除したが退避できなかった」という中途半端な状態になりません。
- WITH の中の文と、外側の問い合わせは、同じスナップショット（データの見え方）で実行されます。WITH の中で変更した結果は、外側からテーブルを読んでも見えず、RETURNING の結果を通してだけ受け渡せます（公式ドキュメント「WITH Queries」。演習の Q7-1-19）。スナップショットについては Phase 6 で扱います。

## 7. 再帰 CTE（予告）

`WITH RECURSIVE` を付けると、CTE の中で自分自身を参照できます。カテゴリの親子のような、段の数が決まっていない階層をたどるのに使います（公式ドキュメント「WITH Queries」の Recursive Queries）。7-2 で扱います。

```sql
WITH RECURSIVE t (n) AS (
    VALUES (1)
    UNION ALL
    SELECT n + 1 FROM t WHERE n < 5
)
SELECT n FROM t;
```

実行結果:

```
 n 
---
 1
 2
 3
 4
 5
(5 rows)
```

## まとめ

- `WITH 名前 AS (...)` で、問い合わせを段階に分けて名前を付けられる。後の CTE から前の CTE を参照できる
- 同じ CTE を何度参照しても、計算は通常 1 回。サブクエリの重複をなくせる
- CTE の列名は `名前 (列名, ...)` で付けられる。テーブルと同じ名前の CTE はテーブルを隠す
- MATERIALIZED / NOT MATERIALIZED は実行の方法を変える指定（結果は同じ。PostgreSQL の拡張）
- WITH の中の INSERT / UPDATE / DELETE は、RETURNING の結果を外側に渡せる。外側からテーブルを読んでも、変更は見えない

## 参照した公式ドキュメント

- WITH Queries（SELECT in WITH、Recursive Queries、Common Table Expression Materialization、Data-Modifying Statements in WITH）
  https://www.postgresql.org/docs/18/queries-with.html
- SELECT（WITH Clause: 前の CTE の参照、列名の指定、同じ名前のテーブルを隠すこと。Compatibility: MATERIALIZED が拡張であること）
  https://www.postgresql.org/docs/18/sql-select.html
