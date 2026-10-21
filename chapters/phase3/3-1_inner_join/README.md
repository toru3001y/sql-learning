# 3-1 INNER JOIN

## 学習目標

- `JOIN ... ON` で、2 つ以上のテーブルの行を組み合わせられる
- テーブルの別名を付けて、列がどのテーブルのものかを明示できる
- 1 対多の結合で、行の数が増えることを説明できる
- 結合した結果を、GROUP BY で集計できる
- 等号以外の条件（範囲）でも結合できる

テーブルの一覧と関係は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. 結合とは

結合は、2 つのテーブルの行を組み合わせて、1 つの表を作る操作です。INNER JOIN（内部結合）では、左のテーブルの各行に対して、結合の条件を満たす右のテーブルの行ごとに、1 行ができます（公式ドキュメント「Queries」の Joined Tables）。

注文明細（order_items）には商品の id しかありません。商品名は products にあるので、結合して取り出します。

```sql
SELECT order_items.order_id, order_items.line_no, products.name, order_items.quantity
FROM order_items
JOIN products ON products.id = order_items.product_id
WHERE order_items.order_id = 1;
```

実行結果:

```
 order_id | line_no |          name           | quantity 
----------+---------+-------------------------+----------
        1 |       1 | メカニカルキーボード K1 |        1
        1 |       2 | Docker 入門 旧版        |        1
(2 rows)
```

- `JOIN テーブル ON 条件` の条件には、WHERE と同じように boolean の式を書きます。条件が true になる行の組み合わせが結果に残ります。
- `INNER JOIN` の `INNER` は省略できます。`JOIN` とだけ書けば、内部結合です（公式ドキュメント「Queries」の Joined Tables）。

## 2. テーブルの別名

テーブル名を毎回書くと長くなるので、FROM と JOIN でテーブルに別名を付けます。

```sql
SELECT oi.order_id, oi.line_no, p.name, oi.quantity
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 1;
```

実行結果:

```
 order_id | line_no |          name           | quantity 
----------+---------+-------------------------+----------
        1 |       1 | メカニカルキーボード K1 |        1
        1 |       2 | Docker 入門 旧版        |        1
(2 rows)
```

- 別名を付けると、その SQL の中では、元のテーブル名では参照できなくなります（公式ドキュメント「Queries」の Table and Column Aliases）。
- `AS` は省略できます（`FROM order_items oi`）が、この教材では列の別名と同じく `AS` を付けます。

## 3. 列名があいまいなとき

両方のテーブルにある列名（id や name など）を、テーブル名や別名を付けずに書くと、どちらの列か決まらないのでエラーになります。

```sql
SELECT id, name, ordered_at
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE o.id = 1;
```

実行結果:

```
ERROR:  column reference "id" is ambiguous
LINE 1: SELECT id, name, ordered_at
               ^
```

- `o.id` のように、別名を付けて書けば解決します。
- 片方のテーブルにしかない列（ordered_at など）は、別名なしでも書けます。ただし、結合する SQL では、すべての列に別名を付けておくと、どのテーブルの列かが読む人にすぐ分かります。

## 4. USING

結合する列の名前が両方のテーブルで同じなら、`USING (列名)` と書けます。`USING (a)` は `ON T1.a = T2.a` の省略形で、結果には a の列が 1 つだけ出ます（公式ドキュメント「Queries」の Joined Tables）。

- この教材のテーブルでは、結合に使う列の名前が両方で同じになっている組み合わせがありません（例: `order_items.product_id` と `products.id`）。そのため、USING は使えません（演習の Q3-1-18）。
- `NATURAL JOIN` は、両方のテーブルにある同じ名前の列すべてで自動的に結合します。テーブルに列を追加しただけで結合の条件が変わるおそれがあるため、公式ドキュメントでも USING より危険だと説明されています。

## 5. 3 つ以上のテーブルの結合

JOIN は続けて書けます。括弧がなければ、左から順に結合されます（公式ドキュメント「Queries」の Joined Tables）。

```sql
SELECT o.id AS 注文id, c.name AS 顧客名, p.name AS 商品名, oi.quantity AS 数量
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE o.id IN (1, 2)
ORDER BY o.id, oi.line_no;
```

実行結果:

```
 注文id |  顧客名   |             商品名             | 数量 
--------+-----------+--------------------------------+------
      1 | 山田 太郎 | メカニカルキーボード K1        |    1
      1 | 山田 太郎 | Docker 入門 旧版               |    1
      2 | 高橋 美咲 | 薄型キーボード L4              |    1
      2 | 高橋 美咲 | Lightning - usb-c 変換ケーブル |    2
      2 | 高橋 美咲 | 果汁100%オレンジジュース       |    1
(5 rows)
```

- 2 つ目以降の JOIN の ON では、それまでに結合したテーブルの列を使えます。

## 6. 1 対多の結合で行が増える

1 つの注文には、複数の明細があります（1 対多）。orders と order_items を結合すると、注文 1 件あたり、明細の数だけ行ができます。

```sql
SELECT o.id, o.ordered_at, oi.line_no
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.id IN (1, 2)
ORDER BY o.id, oi.line_no;
```

実行結果:

```
 id |       ordered_at       | line_no 
----+------------------------+---------
  1 | 2025-01-08 19:42:00+09 |       1
  1 | 2025-01-08 19:42:00+09 |       2
  2 | 2025-01-15 12:10:00+09 |       1
  2 | 2025-01-15 12:10:00+09 |       2
  2 | 2025-01-15 12:10:00+09 |       3
(5 rows)
```

- 注文 1（明細 2 行）と注文 2（明細 3 行）の 2 件が、5 行になっています。注文の情報（ordered_at）が、明細の数だけ繰り返されます。
- このまま `count(*)` で数えると、注文の件数ではなく明細の件数になります（演習の Q3-1-21）。

## 7. 結合してから集計する

結合した結果にも、GROUP BY や集約関数を使えます。処理の順序は FROM（結合を含む）→ WHERE → GROUP BY です（2-4）。

```sql
SELECT c.name AS カテゴリ, sum(oi.quantity) AS 販売数量
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
JOIN categories AS c ON c.id = p.category_id
GROUP BY c.name
ORDER BY 販売数量 DESC;
```

実行結果:

```
  カテゴリ  | 販売数量 
------------+----------
 飲料       |       98
 ケーブル   |       34
 キーボード |       28
 マウス     |       26
 技術書     |       24
 PC周辺機器 |       24
(6 rows)
```

## 8. 等号以外の条件で結合する

ON には、`=` 以外の条件も書けます。価格帯（price_ranges）は、価格の範囲で結合します。

```sql
SELECT p.name, p.price, r.label AS 価格帯
FROM products AS p
JOIN price_ranges AS r ON p.price BETWEEN r.min_price AND r.max_price
WHERE p.category_id = 3
ORDER BY p.price;
```

実行結果:

```
           name            | price |     価格帯     
---------------------------+-------+----------------
 キーボード用パームレスト  |  1980 | 1,000〜2,999円
 薄型キーボード L4         |  5000 | 3,000〜9,999円
 静音キーボード S2         |  9800 | 3,000〜9,999円
 テンキーレスキーボード T3 | 12800 | 10,000円以上
 メカニカルキーボード K1   | 24800 | 10,000円以上
(5 rows)
```

- 1-7 では、価格帯を CASE で分けていました。価格帯をテーブルで持つと、区切りを変えたいときに SQL を直さず、テーブルのデータを変えるだけで済みます。
- 範囲が重なっていると、1 つの商品が 2 つの価格帯と結合されて、行が増えます。範囲に抜けがあると、どの価格帯とも結合されず、行が消えます。

## 9. 相手がない行は消える

INNER JOIN では、結合の条件を満たす相手がない行は、結果に残りません。

```sql
SELECT s.id, s.store, st.prefecture
FROM sales AS s
JOIN stores AS st ON st.name = s.store
WHERE s.id BETWEEN 1 AND 8
ORDER BY s.id;
```

実行結果:

```
 id | store  | prefecture 
----+--------+------------
  1 | 渋谷店 | 東京都
  2 | 渋谷店 | 東京都
  3 | 梅田店 | 大阪府
  4 | 梅田店 | 大阪府
  6 | 渋谷店 | 東京都
  7 | 博多店 | 福岡県
  8 | 渋谷店 | 東京都
(7 rows)
```

- stores にはオンラインがないので、オンラインの売上（id 5 など）は結果から消えています。
- 相手がない行も残したいときは、外部結合（3-2）を使います。

## まとめ

- `JOIN テーブル ON 条件` で、条件が true になる行の組み合わせを作る（INNER は省略できる）
- テーブルに別名を付け、列には別名を付けて書く。両方にある列名を別名なしで書くとエラー
- USING は、結合する列の名前が同じときの省略形。NATURAL JOIN は避ける
- 1 対多の結合では、「1」の側の行が「多」の数だけ繰り返される
- ON には、範囲などの `=` 以外の条件も書ける
- INNER JOIN では、相手がない行は消える

## 参照した公式ドキュメント

- Queries: Table Expressions の Joined Tables（INNER JOIN、ON、USING、NATURAL、結合の順序）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-JOIN
- Queries: Table Expressions の Table and Column Aliases（テーブルの別名、元の名前で参照できないこと）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-TABLE-ALIASES
