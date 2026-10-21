# 3-5 EXISTS / NOT EXISTS と、NOT IN を使うときの注意点

## 学習目標

- EXISTS / NOT EXISTS で、条件に合う行が「あるか」「ないか」を判定できる
- EXISTS と JOIN の結果の行数の違いを説明できる
- NOT IN のサブクエリに NULL が含まれると、結果が 0 行になることがある理由を説明できる
- 「ないものを探す」問い合わせを、NOT EXISTS・NOT IN・LEFT JOIN の中から安全に選べる

テーブルの一覧と関係は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. EXISTS

`EXISTS (サブクエリ)` は、サブクエリが 1 行以上を返せば true、1 行も返さなければ false になります（公式ドキュメント「Subquery Expressions」の EXISTS）。

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
ORDER BY c.id
LIMIT 5;
```

実行結果:

```
 id |   name    
----+-----------
  1 | 山田 太郎
  2 | 鈴木 花子
  3 | 佐藤 健
  4 | 高橋 美咲
  5 | 田中 一郎
(5 rows)
```

- サブクエリは、外側の顧客 c ごとに評価される相関サブクエリです（3-4）。
- 結果は「行があるかどうか」だけで決まり、行の中身は関係ありません。そのため、サブクエリの SELECT には `SELECT 1` と書くのが一般的です（公式ドキュメント「Subquery Expressions」の EXISTS）。
- サブクエリは、1 行見つかった時点で評価を打ち切るのが普通です（同上）。

## 2. NOT EXISTS

`NOT EXISTS (サブクエリ)` は、サブクエリが 1 行も返さないときに true になります。「〜がない」行を探すのに使います。

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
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

- 3-2 の LEFT JOIN + `IS NULL` と同じ結果です。

## 3. EXISTS と JOIN の違い

条件に合う相手が複数あると、JOIN では行が増えますが、EXISTS では増えません。EXISTS は、外側の行ごとに「あるかどうか」だけを判定するからです（公式ドキュメント「Subquery Expressions」の EXISTS）。

```sql
SELECT c.id, c.name
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
WHERE o.status = 'cancelled'
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
  1 | 山田 太郎
  8 | 中村 由美
 10 | 加藤 愛
 12 | 山本 真理
 16 | 木村 修
 16 | 木村 修
 17 | 林 結衣
(7 rows)
```

```sql
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o
              WHERE o.customer_id = c.id AND o.status = 'cancelled')
ORDER BY c.id;
```

実行結果:

```
 id |   name    
----+-----------
  1 | 山田 太郎
  8 | 中村 由美
 10 | 加藤 愛
 12 | 山本 真理
 16 | 木村 修
 17 | 林 結衣
(6 rows)
```

- JOIN では、キャンセルが 2 件ある顧客 16 が 2 行になります。EXISTS では 1 行です。
- 「キャンセルしたことがある顧客の一覧」がほしいなら、EXISTS（または IN）が意図に合っています。JOIN に DISTINCT を付けても同じ結果になりますが、行を増やしてから減らす、回り道の書き方です。

## 4. NOT IN と NULL

`式 NOT IN (サブクエリ)` は、サブクエリのどの行とも等しくなければ true になります。ただし、等しい行がなく、サブクエリの結果に NULL が 1 つでも含まれると、結果は true ではなく NULL になります（公式ドキュメント「Subquery Expressions」の NOT IN）。

「誰も紹介していない顧客」を、NOT IN で探してみます。

```sql
SELECT id, name
FROM customers
WHERE id NOT IN (SELECT referrer_id FROM customers);
```

実行結果:

```
 id | name 
----+------
(0 rows)
```

- 20 人のうち紹介者になっているのは 5 人なので、15 人が出るはずですが、0 行です。
- サブクエリの `referrer_id` には、紹介者がいない顧客の NULL が含まれています。
- 値を並べた `id NOT IN (1, 2, 3, 6, 10, NULL)` は、`id <> 1 AND id <> 2 AND ... AND id <> NULL` の省略形です（公式ドキュメント「Row and Array Comparisons」の NOT IN）。サブクエリの場合も、NULL の扱いは同じです。`id <> NULL` は常に NULL なので、ほかの比較がすべて true でも、全体は true になりません（1-3 の三値論理）。WHERE は true の行だけを残すので、1 行も残りません。
- エラーにならず、「該当者なし」という、それらしい結果になるので、気付きにくい誤りです。

## 5. 安全な書き方

「ないものを探す」ときは、次のどれかを使います。

```sql
SELECT r.id, r.name
FROM customers AS r
WHERE NOT EXISTS (SELECT 1 FROM customers AS c WHERE c.referrer_id = r.id)
ORDER BY r.id;
```

実行結果:

```
 id |   name    
----+-----------
  4 | 高橋 美咲
  5 | 田中 一郎
  7 | 渡辺 翔
  8 | 中村 由美
  9 | 小林 大輔
 11 | 吉田 拓海
 12 | 山本 真理
 13 | 松本 蓮
 14 | 井上 陽菜
 15 | 佐藤 健
 16 | 木村 修
 17 | 林 結衣
 18 | 清水 悠斗
 19 | 森 美月
 20 | 池田 誠
(15 rows)
```

- NOT EXISTS: サブクエリの `c.referrer_id = r.id` は、referrer_id が NULL の行では NULL になり、その行はサブクエリの結果に入りません。そのため、NULL があっても正しく判定できます。
- NOT IN を使うなら、サブクエリに `WHERE referrer_id IS NOT NULL` を付けて、NULL を除きます（演習の Q3-5-11）。
- LEFT JOIN + `IS NULL`（3-2）でも書けます。

どれを使うかの目安:

| 書き方 | NULL が混ざったとき | 備考 |
|---|---|---|
| NOT EXISTS | 正しく判定できる | 迷ったらこれ |
| NOT IN (サブクエリ) | 結果が 0 行になることがある | サブクエリの列が NOT NULL と分かっているとき、または `IS NOT NULL` で除いたときだけ使う |
| LEFT JOIN + IS NULL | 正しく判定できる | 右のテーブルの NOT NULL の列で判定する（3-2 の 2 節） |

- 右のテーブルの列が NOT NULL（主キーなど）なら、NOT IN でも問題は起きません。たとえば `product_id NOT IN (SELECT id FROM products)` の id は主キーなので、NULL は入りません。問題になるのは、NULL が入りうる列をサブクエリで返すときです。

## まとめ

- EXISTS は「1 行でもあるか」、NOT EXISTS は「1 行もないか」を判定する。サブクエリの SELECT は `SELECT 1` でよい
- EXISTS は、相手が複数あっても外側の行を増やさない
- `NOT IN (サブクエリ)` は、サブクエリに NULL が 1 つでもあると、true にならない（結果が 0 行になりうる）
- 「ないものを探す」なら NOT EXISTS が安全。NOT IN を使うなら NULL を除く

## 参照した公式ドキュメント

- Subquery Expressions（EXISTS、IN、NOT IN。NOT IN に NULL が含まれるときの結果）
  https://www.postgresql.org/docs/18/functions-subquery.html
- Row and Array Comparisons（値のリストの NOT IN が `<>` を AND でつないだものの省略形であること、NULL の扱い）
  https://www.postgresql.org/docs/18/functions-comparisons.html
