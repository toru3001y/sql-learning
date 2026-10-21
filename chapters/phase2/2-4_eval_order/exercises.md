# 2-4 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。テーブルの列は [サンプルのテーブル](../../sample-tables.md) を参照してください。エラーになる SQL は、エラーメッセージも読んでから解説と照らし合わせてください。

## Q2-4-01 ★

次の句を、SELECT の処理の順序に並べてください。

`ORDER BY` / `SELECT` / `HAVING` / `FROM` / `LIMIT` / `WHERE` / `GROUP BY`

## Q2-4-02 ★

次の SQL を実行して結果を確かめ、エラーになる理由と直し方を説明してください。

```sql
SELECT item, quantity * unit_price AS 金額
FROM sales
WHERE 金額 >= 10000;
```

## Q2-4-03 ★

sales の品名と金額（`quantity * unit_price`。別名は「金額」）を、金額の多い順に 5 行表示してください。ORDER BY には別名を使ってください。

## Q2-4-04 ★

次の SQL を実行して結果を確かめ、エラーになる理由と直し方を説明してください。

```sql
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING 件数 >= 30;
```

## Q2-4-05 ★

sales の月ごとの件数を、月の順に求めてください。月は `to_char(sold_on, 'YYYY-MM')` で求め、別名を「月」にして、GROUP BY と ORDER BY には別名を使ってください。

## Q2-4-06 ★

次の SQL の `GROUP BY 1` と `ORDER BY 2 DESC` が何を意味するかを説明してください。そのうえで、列の番号を使わない形に書き直してください。

```sql
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY 1
ORDER BY 2 DESC;
```

## Q2-4-07 ★★

次の SQL を実行して結果を確かめ、エラーになる理由と直し方を説明してください。

```sql
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY 売上金額 / 1000;
```

## Q2-4-08 ★★

次の SQL を実行して結果を確かめ、エラーになる理由と直し方を説明してください。

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
WHERE count(*) >= 5
GROUP BY customer_id;
```

## Q2-4-09 ★★

キャンセル以外の注文の、顧客ごとの件数を求めようとして、次の SQL を実行しました。結果を確かめ、エラーになる理由と直し方を説明してください。

```sql
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING status <> 'cancelled';
```

## Q2-4-10 ★★

次の SQL は、「売上金額の多い上位 3 件」を正しく求めています。「先に 3 行を取り出してから並べ替える」のではないことを、処理の順序から説明してください。また、4〜6 位を求めるにはどう書けばよいかも答えてください。

```sql
SELECT id, item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 DESC, id
LIMIT 3;
```

## Q2-4-11 ★★

2-3 の Q2-3-13（`SELECT DISTINCT prefecture FROM customers ORDER BY registered_at`）がエラーになる理由を、処理の順序（DISTINCT と ORDER BY の順序）から説明してください。

## Q2-4-12 ★★★

月ごとの注文件数を求めようとして、次の SQL を書きました。実行して結果を確かめ、月ごとにまとまらない理由を説明してください。そのうえで、月ごとにまとまるように直してください。

```sql
SELECT date_trunc('month', ordered_at) AS ordered_at, count(*) AS 件数
FROM orders
GROUP BY ordered_at
ORDER BY ordered_at;
```

## Q2-4-13 ★★★

次の SQL を実行して結果を確かめ、並び順が価格の順になっていない理由を説明してください。

```sql
SELECT id, name AS price, price AS 価格
FROM products
ORDER BY price
LIMIT 5;
```

## Q2-4-14 ★★★

次の SQL について、各句の処理が終わった時点で行（またはグループ）がいくつ残っているかを、FROM・WHERE・GROUP BY・HAVING・LIMIT の順に答えてください。それぞれの数は、SQL を書いて確かめてください。

```sql
SELECT sold_on, count(*) AS 件数
FROM sales
WHERE store <> 'オンライン'
GROUP BY sold_on
HAVING count(*) >= 2
ORDER BY 件数 DESC, sold_on
LIMIT 5;
```
