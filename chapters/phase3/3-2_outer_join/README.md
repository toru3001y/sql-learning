# 3-2 外部結合（LEFT / RIGHT / FULL）

## 学習目標

- LEFT JOIN で、相手がない行も残して結合できる
- 外部結合と `IS NULL` を組み合わせて、相手がない行を見つけられる
- 外部結合した結果を集計するとき、`count(*)` と `count(列)` を使い分けられる
- 条件を ON に書く場合と WHERE に書く場合の結果の違いを説明できる
- RIGHT JOIN・FULL JOIN の結果を説明できる

テーブルの一覧と関係は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. LEFT JOIN

LEFT JOIN は、まず内部結合を行い、その後、右のテーブルに相手がない左のテーブルの行を、右の列を NULL にして加えます。そのため、左のテーブルの行は必ず 1 行以上残ります（公式ドキュメント「Queries」の Joined Tables）。

```sql
SELECT c.id, c.name, o.id AS 注文id, o.ordered_at
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE c.id >= 16
ORDER BY c.id, o.id;
```

実行結果:

```
 id |   name    | 注文id |       ordered_at       
----+-----------+--------+------------------------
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
(13 rows)
```

- 顧客 18〜20 は注文がないので、INNER JOIN なら消えます。LEFT JOIN では、注文の列を NULL にして 1 行ずつ残ります。
- `LEFT OUTER JOIN` の `OUTER` は省略できます（公式ドキュメント「Queries」の Joined Tables）。

## 2. 相手がない行を見つける

LEFT JOIN で残った「相手がない行」は、右のテーブルの列が NULL になっています。右のテーブルの主キー（NOT NULL の列）が NULL の行を探せば、相手がない行だけを取り出せます。

```sql
SELECT c.id, c.name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.id IS NULL
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
 18 | 清水 悠斗
 19 | 森 美月
 20 | 池田 誠
(3 rows)
```

- `o.id` のように、元のテーブルで NOT NULL の列を使います。元から NULL が入りうる列（shipped_at など）を使うと、「相手がない」のか「相手はあるが値が NULL」なのか区別できません。
- 同じことは、NOT EXISTS（3-5）でも書けます。

## 3. 外部結合と集計

顧客ごとの注文件数を、注文 0 件の顧客も含めて出すには、LEFT JOIN してから集計します。このとき、`count(*)` ではなく `count(右のテーブルの列)` を使います。

```sql
SELECT c.id, count(*) AS count_star, count(o.id) AS count_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE c.id >= 15
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id | count_star | count_id 
----+------------+----------
 15 |          2 |        2
 16 |          2 |        2
 17 |          8 |        8
 18 |          1 |        0
 19 |          1 |        0
 20 |          1 |        0
(6 rows)
```

- 注文のない顧客 18〜20 も、LEFT JOIN で 1 行残っています。`count(*)` はその 1 行を数えるので 1 になります。
- `count(o.id)` は NULL を数えない（2-1）ので、正しく 0 になります。

## 4. RIGHT JOIN

RIGHT JOIN は、LEFT JOIN の左右を逆にしたものです。右のテーブルの行が必ず残ります（公式ドキュメント「Queries」の Joined Tables）。

```sql
SELECT c.id, c.name
FROM orders AS o
RIGHT JOIN customers AS c ON c.id = o.customer_id
WHERE o.id IS NULL
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
 18 | 清水 悠斗
 19 | 森 美月
 20 | 池田 誠
(3 rows)
```

- 2 節の LEFT JOIN と同じ結果です。`A RIGHT JOIN B` は、`B LEFT JOIN A` と同じ結果になります。
- LEFT と RIGHT を混ぜると読みにくくなるので、この教材では「残したいテーブルを左に書いて LEFT JOIN」に統一します。

## 5. FULL JOIN

FULL JOIN は、両方のテーブルの、相手がない行を残します。左に相手がない行は左の列を NULL に、右に相手がない行は右の列を NULL にして加えます（公式ドキュメント「Queries」の Joined Tables）。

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

- 新宿店は、stores にはあるが sales に売上がないので、売上の店舗の列が NULL です。
- オンラインは、sales にはあるが stores にないので、店舗マスタの列が NULL です。
- 2 つのデータの突き合わせ（片方にしかないものを探す）によく使います。

## 6. 条件を ON に書くか WHERE に書くか

外部結合では、条件を ON に書くか WHERE に書くかで、結果が変わります。ON の条件は結合の前に、WHERE の条件は結合の後に処理されるからです。内部結合では違いは出ませんが、外部結合では大きく違います（公式ドキュメント「Queries」の Joined Tables）。

キャンセル以外の注文の件数を、顧客ごとに数える例です。

```sql
SELECT c.id, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id AND o.status <> 'cancelled'
WHERE c.id >= 15
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id | 注文件数 
----+----------
 15 |        2
 16 |        0
 17 |        7
 18 |        0
 19 |        0
 20 |        0
(6 rows)
```

```sql
SELECT c.id, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE c.id >= 15
  AND o.status <> 'cancelled'
GROUP BY c.id
ORDER BY c.id;
```

実行結果:

```
 id | 注文件数 
----+----------
 15 |        2
 17 |        7
(2 rows)
```

- ON に書いた場合: 「キャンセル以外の注文」を相手として結合します。相手がない顧客（キャンセルしかない 16、注文のない 18〜20）も、0 件として残ります。
- WHERE に書いた場合: 結合した後で行を絞ります。相手がない顧客の行は `o.status` が NULL で、`NULL <> 'cancelled'` は NULL なので、WHERE で消えます（1-3）。顧客 16 は、キャンセルの注文の行だけなので、それも消えます。
- 結果として、WHERE に右のテーブルの条件を書くと、外部結合が内部結合と同じ結果になってしまいます。
- 左のテーブルの条件（`c.id >= 15`）は、WHERE に書いてかまいません。

## 7. 外部結合の後の内部結合

外部結合で残した行が、その後の INNER JOIN で消えることがあります。

```sql
SELECT c.id, o.id AS 注文id, oi.line_no
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE c.id >= 18
ORDER BY c.id;
```

実行結果:

```
 id | 注文id | line_no 
----+--------+---------
(0 rows)
```

- 結果は 0 行です。LEFT JOIN で残った顧客 18〜20 の行は `o.id` が NULL なので、次の INNER JOIN の `oi.order_id = o.id` が true にならず、消えています。
- 残したい場合は、後の JOIN も LEFT JOIN にします（演習の Q3-2-21）。

## 8. データのない月を補う

2-2 では、注文のない月（2025-08）は GROUP BY の結果に出ませんでした。月の一覧（months）を左にして LEFT JOIN すると、0 件の月も出せます。

```sql
SELECT m.month, count(o.id) AS 注文件数
FROM months AS m
LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
WHERE m.month BETWEEN '2025-06-01' AND '2025-10-01'
GROUP BY m.month
ORDER BY m.month;
```

実行結果:

```
   month    | 注文件数 
------------+----------
 2025-06-01 |        3
 2025-07-01 |        3
 2025-08-01 |        0
 2025-09-01 |        3
 2025-10-01 |        4
(5 rows)
```

- 「全体の一覧（マスタ）」を左に置き、「実績」を LEFT JOIN するのが、0 件を補う基本の形です。

## まとめ

- LEFT JOIN は、左のテーブルの行を必ず残し、相手がない行の右の列を NULL にする
- 相手がない行は、右のテーブルの NOT NULL の列（主キーなど）が `IS NULL` の行
- 外部結合の後の件数は `count(右の列)` で数える。`count(*)` だと 0 件が 1 になる
- 右のテーブルの条件は ON に書く。WHERE に書くと、相手がない行が消えて内部結合と同じになる
- `A RIGHT JOIN B` は `B LEFT JOIN A` と同じ。FULL JOIN は両方の相手がない行を残す
- 外部結合の後に INNER JOIN を続けると、残した行が消えることがある

## 参照した公式ドキュメント

- Queries: Table Expressions の Joined Tables（LEFT / RIGHT / FULL の定義、OUTER の省略、ON と WHERE の違い）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-JOIN
