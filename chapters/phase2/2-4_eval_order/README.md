# 2-4 句の評価順序

## 学習目標

- SELECT の各句が処理される順序を説明できる
- 別名を使える句と使えない句を、処理の順序から説明できる
- 集約関数を書ける句と書けない句を、処理の順序から説明できる
- 別名と列名が同じときに、GROUP BY と ORDER BY がそれぞれどちらと解釈するかを説明できる
- エラーメッセージから、どの句のどの書き方が問題かを読み取れる

テーブルの一覧は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. SELECT の処理の順序

公式ドキュメント「SELECT」の説明では、SELECT は次の順序で処理されます（この教材で扱っていない WITH・UNION・FOR UPDATE などは省きました）。

| 順序 | 句 | 処理 |
|---|---|---|
| 1 | FROM | 行を取り出す |
| 2 | WHERE | 条件に合わない行を除く |
| 3 | GROUP BY | グループにまとめ、集約関数を計算する（集約関数があれば、GROUP BY がなくても 1 つのグループにする） |
| 4 | HAVING | 条件に合わないグループを除く |
| 5 | SELECT | 出力する列（式）を計算する |
| 6 | DISTINCT | 重複した行を除く |
| 7 | ORDER BY | 並べ替える |
| 8 | LIMIT / OFFSET | 結果の一部だけを返す |

- 書く順序（SELECT → FROM → WHERE → …）と、処理の順序は違います。SELECT は書くときは先頭ですが、処理は FROM・WHERE・GROUP BY・HAVING の後です。
- DISTINCT ON だけは例外で、公式ドキュメント「Queries」の DISTINCT の節に「DISTINCT ON の処理は ORDER BY の並べ替えの後に行われる」とあります。DISTINCT ON が ORDER BY の順序で「最初の 1 行」を選べるのは、このためです（2-3）。
- この順序は、SQL の意味（どの句で何が見えるか）を決めるものです。実際の実行でこの順に処理されるかどうかは、このページには書かれていません【未確認】。実際の実行の手順（実行計画）は、Phase 8 の EXPLAIN で扱います。

この章では、この順序を使って、次のような疑問に答えます。

- なぜ WHERE では SELECT の別名が使えないのか
- なぜ WHERE には集約関数が書けないのか
- なぜ ORDER BY では別名が使えるのか

## 2. 別名を使える場所

SELECT で付けた別名（出力の列の名前）は、ORDER BY と GROUP BY では使えますが、WHERE と HAVING では使えません。WHERE と HAVING では、式をそのまま書く必要があります（公式ドキュメント「SELECT」の SELECT リストの説明）。

| 句 | 別名 | 理由（処理の順序から） |
|---|---|---|
| WHERE | × | SELECT（5）より前（2）に処理されるので、別名がまだない |
| GROUP BY | ○（PostgreSQL の拡張） | 下の説明を参照 |
| HAVING | × | SELECT（5）より前（4）に処理される |
| ORDER BY | ○ | SELECT（5）の後（7）に処理される |

WHERE で別名を使うと、「その列はない」というエラーになります。

```sql
SELECT item, quantity * unit_price AS 金額
FROM sales
WHERE 金額 >= 5000;
```

実行結果:

```
ERROR:  column "金額" does not exist
LINE 3: WHERE 金額 >= 5000;
              ^
HINT:  Perhaps you meant to reference the column "sales.id".
```

WHERE には、式をそのまま書きます。

```sql
SELECT item, quantity * unit_price AS 金額
FROM sales
WHERE quantity * unit_price >= 5000
ORDER BY 金額 DESC;
```

実行結果:

```
        item        | 金額 
--------------------+------
 技術書             | 7600
 技術書             | 7600
 モバイルバッテリー | 5960
(3 rows)
```

- ORDER BY では、別名の `金額` を使えています。

### GROUP BY の別名は PostgreSQL の拡張

GROUP BY は SELECT より前に処理されますが、PostgreSQL では GROUP BY に SELECT の別名を書けます。公式ドキュメント「SELECT」の処理の順序の説明にも、「出力の列は名目上は次の手順（SELECT）で計算されるが、GROUP BY でも名前や番号で参照できる」とあります。

- SQL-92 の標準では、ORDER BY に書けるのは出力の列の名前か番号だけで、GROUP BY に書けるのは入力の列の名前に基づく式だけです。PostgreSQL は、どちらの句にも、もう一方の書き方を認めるように拡張しています（公式ドキュメント「SELECT」の Compatibility）。
- 処理の順序だけでは説明できない、PostgreSQL が特別に認めている書き方だと考えてください。

```sql
SELECT to_char(sold_on, 'YYYY-MM') AS 月, count(*) AS 件数
FROM sales
GROUP BY 月
ORDER BY 月;
```

実行結果:

```
   月    | 件数 
---------+------
 2026-04 |   35
 2026-05 |   41
 2026-06 |   44
(3 rows)
```

- 2-2 では、GROUP BY と ORDER BY に `to_char(sold_on, 'YYYY-MM')` を繰り返し書いていました。PostgreSQL では、別名で書けます。

## 3. ORDER BY の別名は、単独でしか使えない

ORDER BY で別名を使えるのは、別名を**そのまま**書いたときだけです。別名を式の中で使うとエラーになります（公式ドキュメント「Queries」の ORDER BY の節）。

```sql
SELECT item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 * -1
LIMIT 3;
```

実行結果:

```
ERROR:  column "金額" does not exist
LINE 3: ORDER BY 金額 * -1
                 ^
HINT:  Perhaps you meant to reference the column "sales.id".
```

- 公式ドキュメントでは、あいまいさを減らすための制限だと説明されています。
- 式で並べたい場合は、別名を使わずに元の式を書きます（例: `ORDER BY quantity * unit_price * -1`）。

## 4. 列の番号

ORDER BY と GROUP BY には、出力の列の番号（SELECT の何番目の列か）も書けます（公式ドキュメント「Queries」の ORDER BY の節、「SELECT」の GROUP BY 句の説明）。

```sql
SELECT store, count(*) AS 件数
FROM sales
GROUP BY 1
ORDER BY 2 DESC;
```

実行結果:

```
   store    | 件数 
------------+------
 オンライン |   38
 渋谷店     |   35
 梅田店     |   31
 博多店     |   16
(4 rows)
```

- 短く書けますが、SELECT の列の順序を変えると意味が変わります。アプリのコードに残す SQL では、列名か別名で書く方が安全です。

## 5. 集約関数を書ける場所

集約関数は、WHERE には書けません。WHERE は、集約関数の結果ができる前に処理されるからです（公式ドキュメント「Aggregate Expressions」）。

| 句 | 集約関数 | 理由（処理の順序から） |
|---|---|---|
| WHERE | × | 集約（3）より前（2）に処理される |
| HAVING | ○ | 集約（3）の後（4）に処理される |
| SELECT | ○ | 集約（3）の後（5）に処理される |
| ORDER BY | ○（実行結果で確認） | 集約（3）の後（7）に処理される |

- 公式ドキュメント「Aggregate Expressions」には、「集約式を書けるのは SELECT の出力の列と HAVING だけで、WHERE などのほかの句では禁止」とあります。
- ただし、実際には ORDER BY に集約関数を書いても動きます（2-2 の 6 節の `ORDER BY sum(quantity) DESC`）。ドキュメントの記述と実際の動作の関係は確認できていません【未確認】。この表の ORDER BY の行は、実行結果を根拠にしています。

```sql
SELECT store, count(*) AS 件数
FROM sales
WHERE count(*) >= 30
GROUP BY store;
```

実行結果:

```
ERROR:  aggregate functions are not allowed in WHERE
LINE 3: WHERE count(*) >= 30
              ^
```

- 逆に、HAVING には、グループ化した列か集約関数しか書けません。HAVING はグループを絞る句なので、グループ化されていない列の値は 1 つに決まらないからです（公式ドキュメント「SELECT」の HAVING 句の説明。演習の Q2-4-09）。

## 6. 別名と列名が同じとき

別名が、テーブルの列名と同じ場合があります。このとき、GROUP BY と ORDER BY では解釈が**逆**になります（公式ドキュメント「SELECT」の GROUP BY 句・ORDER BY 句の説明）。

- GROUP BY: 入力の列（テーブルの列）と解釈する
- ORDER BY: 出力の列（SELECT の別名）と解釈する

```sql
SELECT to_char(sold_on, 'YYYY-MM') AS sold_on, count(*) AS 件数
FROM sales
GROUP BY sold_on
ORDER BY sold_on
LIMIT 5;
```

実行結果:

```
 sold_on | 件数 
---------+------
 2026-04 |    1
 2026-04 |    3
 2026-04 |    2
 2026-04 |    2
 2026-04 |    1
(5 rows)
```

- 別名 `sold_on` はテーブルの列 sold_on と同じ名前です。GROUP BY の `sold_on` はテーブルの列（日付）と解釈されるので、月ごとではなく**日ごと**にグループ化されています。
- 結果の月の列には、同じ月が何行も出ていて、件数も日ごとの件数です。エラーにならないので、気付きにくい誤りです。
- 別名には、テーブルの列名と同じ名前を付けないようにします。

## まとめ

- 処理の順序: FROM → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT / OFFSET（DISTINCT ON は ORDER BY の後）
- WHERE・HAVING では別名を使えない。ORDER BY では使える（ただし単独で書いたときだけ）。GROUP BY の別名は PostgreSQL の拡張
- 集約関数は、WHERE には書けない。HAVING・SELECT・ORDER BY には書ける
- 別名とテーブルの列名が同じとき、GROUP BY はテーブルの列、ORDER BY は別名と解釈する。同じ名前の別名は付けない

## 参照した公式ドキュメント

- SELECT（処理の順序、GROUP BY 句・HAVING 句・ORDER BY 句、SELECT リストの別名を使える場所、Compatibility）
  https://www.postgresql.org/docs/18/sql-select.html
- Queries: Sorting Rows（ORDER BY で別名と列の番号を使えること、別名を式の中で使えないこと）
  https://www.postgresql.org/docs/18/queries-order.html
- Queries: Select Lists の DISTINCT（DISTINCT ON は ORDER BY の後に処理されること）
  https://www.postgresql.org/docs/18/queries-select-lists.html#QUERIES-DISTINCT
- Aggregate Expressions（集約関数を書ける場所）
  https://www.postgresql.org/docs/18/sql-expressions.html#SYNTAX-AGGREGATES
