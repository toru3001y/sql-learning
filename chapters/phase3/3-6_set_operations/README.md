# 3-6 集合演算（UNION / INTERSECT / EXCEPT）

## 学習目標

- UNION / UNION ALL で、2 つの問い合わせの結果を縦につなげられる
- INTERSECT / EXCEPT で、両方にある行・片方にだけある行を求められる
- 集合演算の条件（列の数と型）と、ORDER BY・LIMIT を書く位置を説明できる
- VALUES で、テーブルを作らずに小さな表を用意できる

テーブルの一覧と関係は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. UNION と UNION ALL

`問い合わせ1 UNION 問い合わせ2` は、問い合わせ 2 の結果を問い合わせ 1 の結果に加えます。UNION は DISTINCT と同じように重複した行を除き、UNION ALL は除きません（公式ドキュメント「Queries」の Combining Queries）。

```sql
SELECT prefecture FROM stores
UNION
SELECT prefecture FROM customers
ORDER BY prefecture;
```

実行結果:

```
 prefecture 
------------
 京都府
 北海道
 大阪府
 愛知県
 東京都
 沖縄県
 神奈川県
 福岡県
(8 rows)
```

```sql
SELECT count(*) AS 行数
FROM (SELECT prefecture FROM stores
      UNION ALL
      SELECT prefecture FROM customers) AS t;
```

実行結果:

```
 行数 
------
   24
(1 row)
```

- UNION は 8 行（都道府県の種類）、UNION ALL は 24 行（stores 4 行 + customers 20 行）です。
- 結果の行の順序は、「1 の後に 2」になるとは限りません（同上）。順序が必要なら ORDER BY を書きます。
- 重複を除く必要がなければ、UNION ALL を使います。UNION は重複を除くために、結果の行どうしを比べる処理が加わります（実際にどれだけ重くなるかは、Phase 8 の実行計画で扱います）。

## 2. INTERSECT と EXCEPT

- `INTERSECT`: 両方の結果にある行
- `EXCEPT`: 問い合わせ 1 の結果にあって、問い合わせ 2 の結果にない行（差）

どちらも、ALL を付けなければ重複した行を除きます（公式ドキュメント「Queries」の Combining Queries）。

```sql
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
INTERSECT
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
ORDER BY customer_id;
```

実行結果:

```
 customer_id 
-------------
           1
           2
           3
           4
           5
           6
           8
          10
          12
          17
(10 rows)
```

- 2025 年前半にも 2026 年にも注文した顧客です。

```sql
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
EXCEPT
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
ORDER BY customer_id;
```

実行結果:

```
 customer_id 
-------------
          16
(1 row)
```

- 2025 年前半には注文したが、2026 年には注文していない顧客です。
- EXCEPT は、順序を入れ替えると結果が変わります。

## 3. 列の数と型をそろえる

集合演算をするには、2 つの問い合わせが同じ数の列を返し、対応する列の型が互換である必要があります（公式ドキュメント「Queries」の Combining Queries）。型は、CASE と同じ規則で 1 つにそろえられます（公式ドキュメント「UNION, CASE, and Related Constructs」）。

```sql
SELECT id, name FROM stores
UNION
SELECT id FROM price_ranges;
```

実行結果:

```
ERROR:  each UNION query must have the same number of columns
LINE 3: SELECT id FROM price_ranges;
               ^
```

- 列の数が違うのでエラーです。

```sql
SELECT name FROM stores
UNION
SELECT id FROM price_ranges;
```

実行結果:

```
ERROR:  UNION types text and bigint cannot be matched
LINE 3: SELECT id FROM price_ranges;
               ^
```

- text と bigint は 1 つの型にそろえられないので、エラーです。

結果の列名は、最初の問い合わせの列名になります。

```sql
SELECT name AS 名前, prefecture FROM stores WHERE id = 1
UNION ALL
SELECT label, 'なし' FROM price_ranges WHERE id = 1;
```

実行結果:

```
    名前     | prefecture 
-------------+------------
 渋谷店      | 東京都
 1,000円未満 | なし
(2 rows)
```

- 2 つ目の問い合わせの列名（label など）は使われていません。【未確認】: 列名が最初の問い合わせから決まることは、公式ドキュメントで記述を見つけられなかったので、上の実行結果を根拠にしています。

## 4. ORDER BY と LIMIT の位置

集合演算の最後に書いた ORDER BY と LIMIT は、集合演算の**結果全体**に対して働きます（公式ドキュメント「Queries」の Combining Queries）。

- `SELECT a FROM b UNION SELECT x FROM y LIMIT 10` は、`(SELECT a FROM b UNION SELECT x FROM y) LIMIT 10` の意味になります。
- それぞれの問い合わせに ORDER BY や LIMIT を付けたいときは、その問い合わせを括弧で囲みます（演習の Q3-6-18）。
- 集合演算の結果に対する ORDER BY に書けるのは、出力の列の名前か番号だけで、式は書けません（公式ドキュメント「SELECT」の ORDER BY 句の説明）。

```sql
SELECT name FROM stores
UNION
SELECT store FROM sales
ORDER BY length(name);
```

実行結果:

```
ERROR:  invalid UNION/INTERSECT/EXCEPT ORDER BY clause
LINE 4: ORDER BY length(name);
                 ^
DETAIL:  Only result column names can be used, not expressions or functions.
HINT:  Add the expression/function to every SELECT, or move the UNION into a FROM clause.
```

## 5. 組み合わせたときの順序

集合演算を 3 つ以上組み合わせるときは、括弧がなければ UNION と EXCEPT は左から順に処理され、INTERSECT はそれらより先に結び付きます（公式ドキュメント「Queries」の Combining Queries）。

- `A UNION B INTERSECT C` は `A UNION (B INTERSECT C)` の意味です。
- 意図をはっきりさせるため、3 つ以上を組み合わせるときは括弧を書きます。

## 6. VALUES で小さな表を作る

`VALUES (値, ...), (値, ...)` は、ディスク上にテーブルを作らずに「定数の表」を作ります。FROM 句で使うときは、別名と列名を付けます（公式ドキュメント「Queries」の VALUES Lists）。

```sql
SELECT *
FROM (VALUES ('cash', '現金'), ('card', 'カード'), ('qr', 'QR決済')) AS t (code, label);
```

実行結果:

```
 code | label  
------+--------
 cash | 現金
 card | カード
 qr   | QR決済
(3 rows)
```

- 列名を付けないと、`column1`、`column2` という名前になります。この名前は SQL 標準で決まっておらず、データベースによって違うので、列名を付けるのがよいとされています（同上）。
- VALUES は、SELECT を書ける場所ならどこにでも書けます。JOIN の相手にすることもできます（演習の Q3-6-14）。

## まとめ

- UNION は重複を除いてつなぐ。UNION ALL は除かない。重複を除く必要がなければ UNION ALL
- INTERSECT は両方にある行、EXCEPT は片方にだけある行
- 集合演算の 2 つの問い合わせは、列の数と型をそろえる。列名は最初の問い合わせのもの
- 最後の ORDER BY / LIMIT は結果全体に働く。ORDER BY には列の名前か番号だけ。個々の問い合わせに付けるなら括弧で囲む
- INTERSECT は UNION・EXCEPT より先に結び付く。3 つ以上なら括弧を書く
- VALUES で定数の表を作れる。別名と列名を付ける

## 参照した公式ドキュメント

- Queries: Combining Queries（UNION / INTERSECT / EXCEPT、ALL、互換性、結合の順序、LIMIT の位置）
  https://www.postgresql.org/docs/18/queries-union.html
- Queries: VALUES Lists（VALUES、列名の既定値）
  https://www.postgresql.org/docs/18/queries-values.html
- UNION, CASE, and Related Constructs（型のそろえ方）
  https://www.postgresql.org/docs/18/typeconv-union-case.html
- SELECT（集合演算の結果に対する ORDER BY は、列の名前か番号だけ）
  https://www.postgresql.org/docs/18/sql-select.html
