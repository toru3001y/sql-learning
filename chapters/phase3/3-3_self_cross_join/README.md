# 3-3 自己結合と CROSS JOIN

## 学習目標

- 同じテーブルに 2 つの別名を付けて、自己結合できる
- 自己結合で、紹介者や親カテゴリのような「同じテーブルの別の行」を参照できる
- 同じテーブルの行どうしを比べて、組み合わせ（ペア）を作れる
- CROSS JOIN の結果の行数を説明できる
- CROSS JOIN で組み合わせを作ってから外部結合し、実績が 0 の組み合わせを出せる

テーブルの一覧と関係は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. 自己結合

customers の referrer_id（紹介者）は、同じ customers の id を参照しています。紹介者の名前を出すには、customers を customers と結合します。これを自己結合といいます。

自己結合では、同じテーブルに別々の別名を付けて、2 つのテーブルのように扱います。別名は必須です（公式ドキュメント「Queries」の Table and Column Aliases）。

```sql
SELECT c.id, c.name, r.id AS 紹介者id, r.name AS 紹介者名
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 紹介者id |  紹介者名   
----+-------------+----------+-------------
  2 | 鈴木 花子   |        1 | 山田 太郎
  4 | 高橋 美咲   |        2 | 鈴木 花子
  6 | 伊藤 さくら |        1 | 山田 太郎
 10 | 加藤 愛     |        3 | 佐藤 健
 13 | 松本 蓮     |        6 | 伊藤 さくら
 17 | 林 結衣     |       10 | 加藤 愛
(6 rows)
```

- `c` は「紹介された顧客」、`r` は「紹介者」の役割です。同じテーブルでも、別名ごとに別の行を指せます。
- 別名を付けないと、同じテーブル名が 2 回出てくるので、エラーになります（演習の Q3-3-07）。

紹介者がいない顧客も出すには、LEFT JOIN にします（3-2）。

```sql
SELECT c.id, c.name, r.name AS 紹介者名
FROM customers AS c
LEFT JOIN customers AS r ON r.id = c.referrer_id
WHERE c.id <= 6
ORDER BY c.id;
```

実行結果:

```
 id |    name     | 紹介者名  
----+-------------+-----------
  1 | 山田 太郎   | (null)
  2 | 鈴木 花子   | 山田 太郎
  3 | 佐藤 健     | (null)
  4 | 高橋 美咲   | 鈴木 花子
  5 | 田中 一郎   | (null)
  6 | 伊藤 さくら | 山田 太郎
(6 rows)
```

## 2. 逆の向きにたどる

「ある顧客が紹介した人」を出すには、結合の向きを逆にします。紹介者の側を左に置き、「referrer_id が自分の id である顧客」を結合します。

```sql
SELECT r.id, r.name AS 紹介者名, c.name AS 紹介された顧客
FROM customers AS r
JOIN customers AS c ON c.referrer_id = r.id
ORDER BY r.id, c.id;
```

実行結果:

```
 id |  紹介者名   | 紹介された顧客 
----+-------------+----------------
  1 | 山田 太郎   | 鈴木 花子
  1 | 山田 太郎   | 伊藤 さくら
  2 | 鈴木 花子   | 高橋 美咲
  3 | 佐藤 健     | 加藤 愛
  6 | 伊藤 さくら | 松本 蓮
 10 | 加藤 愛     | 林 結衣
(6 rows)
```

- 山田 太郎（1）は、2 人を紹介しています。1 対多なので、紹介者の行が繰り返されます（3-1）。

## 3. 2 段以上たどる

categories の parent_id（親カテゴリ）も、同じ categories を参照しています。親の親（2 段上）は、自己結合をもう 1 回重ねてたどります。

```sql
SELECT c.name AS カテゴリ, p.name AS 親, g.name AS 親の親
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
LEFT JOIN categories AS g ON g.id = p.parent_id
ORDER BY c.id;
```

実行結果:

```
  カテゴリ  |     親     | 親の親 
------------+------------+--------
 家電       | (null)     | (null)
 PC周辺機器 | 家電       | (null)
 キーボード | PC周辺機器 | 家電
 マウス     | PC周辺機器 | 家電
 ケーブル   | PC周辺機器 | 家電
 書籍       | (null)     | (null)
 技術書     | 書籍       | (null)
 食品       | (null)     | (null)
 飲料       | 食品       | (null)
 菓子       | 食品       | (null)
(10 rows)
```

- 1 回の自己結合で 1 段たどれます。段の数が決まっていれば、その回数だけ結合すれば済みます。
- 何段あるか決まっていない階層を最後までたどる方法（再帰 CTE）は、Phase 7 で扱います。

## 4. 同じテーブルの行どうしを比べる

自己結合の条件は、`=` でなくてもかまいません。同じ都道府県の顧客のペアを作ります。

```sql
SELECT a.name AS 顧客1, b.name AS 顧客2, a.prefecture
FROM customers AS a
JOIN customers AS b ON b.prefecture = a.prefecture AND a.id < b.id
WHERE a.prefecture = '大阪府'
ORDER BY a.id, b.id;
```

実行結果:

```
   顧客1   |   顧客2   | prefecture 
-----------+-----------+------------
 佐藤 健   | 中村 由美 | 大阪府
 佐藤 健   | 加藤 愛   | 大阪府
 佐藤 健   | 林 結衣   | 大阪府
 中村 由美 | 加藤 愛   | 大阪府
 中村 由美 | 林 結衣   | 大阪府
 加藤 愛   | 林 結衣   | 大阪府
(6 rows)
```

- `a.id < b.id` がないと、自分自身とのペア（a と a）と、順序だけが違う同じペア（a と b、b と a）も出てきます（演習の Q3-3-12）。
- 大阪府の顧客は 4 人なので、ペアは 4 × 3 ÷ 2 = 6 組です。

## 5. CROSS JOIN

CROSS JOIN は、2 つのテーブルの行のすべての組み合わせ（直積）を作ります。行数が N と M のテーブルなら、結果は N × M 行です（公式ドキュメント「Queries」の Joined Tables）。

```sql
SELECT st.name, r.label
FROM stores AS st
CROSS JOIN price_ranges AS r
WHERE st.id <= 2
ORDER BY st.id, r.id;
```

実行結果:

```
  name  |     label      
--------+----------------
 渋谷店 | 1,000円未満
 渋谷店 | 1,000〜2,999円
 渋谷店 | 3,000〜9,999円
 渋谷店 | 10,000円以上
 梅田店 | 1,000円未満
 梅田店 | 1,000〜2,999円
 梅田店 | 3,000〜9,999円
 梅田店 | 10,000円以上
(8 rows)
```

- 店舗 2 つ × 価格帯 4 つで、8 行です。
- `FROM T1 CROSS JOIN T2` は、`FROM T1 INNER JOIN T2 ON TRUE` や `FROM T1, T2` と同じです（公式ドキュメント「Queries」の Joined Tables）。
- 結合の条件を書き忘れても、CROSS JOIN と同じ結果になります。行数が掛け算で増えるので、大きなテーブルでは非常に重くなります（演習の Q3-3-16）。

## 6. 組み合わせを作ってから外部結合する

店舗ごと・月ごとの売上金額を、売上のない組み合わせも 0 として出したいとします。GROUP BY だけでは、データのない組み合わせは出ません（2-2）。

先に CROSS JOIN で「店舗 × 月」のすべての組み合わせを作り、そこに売上を LEFT JOIN します。

```sql
SELECT st.name, m.month, COALESCE(sum(s.quantity * s.unit_price), 0) AS 売上金額
FROM stores AS st
CROSS JOIN months AS m
LEFT JOIN sales AS s ON s.store = st.name
                   AND date_trunc('month', s.sold_on)::date = m.month
WHERE m.month >= '2026-04-01'
GROUP BY st.name, m.month
ORDER BY st.name, m.month;
```

実行結果:

```
  name  |   month    | 売上金額 
--------+------------+----------
 博多店 | 2026-04-01 |     7120
 博多店 | 2026-05-01 |     1260
 博多店 | 2026-06-01 |     6570
 新宿店 | 2026-04-01 |        0
 新宿店 | 2026-05-01 |        0
 新宿店 | 2026-06-01 |        0
 梅田店 | 2026-04-01 |     7350
 梅田店 | 2026-05-01 |    18166
 梅田店 | 2026-06-01 |    11878
 渋谷店 | 2026-04-01 |     9510
 渋谷店 | 2026-05-01 |    12680
 渋谷店 | 2026-06-01 |    14488
(12 rows)
```

- 新宿店は売上がないので、3 か月とも 0 になっています。
- sales の条件（店舗と月）は、どちらも LEFT JOIN の ON に書きます。WHERE に書くと、相手がない組み合わせが消えます（3-2 の 6 節）。

## まとめ

- 自己結合は、同じテーブルに別々の別名を付けて結合する。別名は必須
- 紹介者や親カテゴリは、`r.id = c.referrer_id` のように、参照している列と主キーで結合する。逆の向きにたどれば「紹介した人」「子カテゴリ」になる
- 2 段上は、自己結合を 2 回重ねる。段の数が決まっていない階層は Phase 7
- 行どうしのペアは、`a.id < b.id` で自分自身と重複を除く
- CROSS JOIN は N × M 行。組み合わせを作ってから LEFT JOIN すると、0 件の組み合わせも出せる

## 参照した公式ドキュメント

- Queries: Table Expressions の Joined Tables（CROSS JOIN の行数、ON TRUE やカンマとの関係）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-JOIN
- Queries: Table Expressions の Table and Column Aliases（自己結合では別名が必要なこと）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-TABLE-ALIASES
- Date/Time Functions and Operators（`date - date` が日数を返すこと。解答の Q3-3-18 で使用）
  https://www.postgresql.org/docs/18/functions-datetime.html
