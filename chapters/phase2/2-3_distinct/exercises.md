# 2-3 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。テーブルの列は [サンプルのテーブル](../../sample-tables.md) を参照してください。列名の指定がない問題では、別名は自由に付けてかまいません。並び順の指定がない問題では、行の順序は `answers.md` と違っていてもかまいません。

## Q2-3-01 ★

customers の都道府県を、重複なく表示してください。

## Q2-3-02 ★

orders から、一度でも注文したことのある顧客の id を、重複なく、id の順に表示してください。

## Q2-3-03 ★

order_items から、一度でも注文されたことのある商品の種類の数を求めてください。

## Q2-3-04 ★

sales の店舗と分類の組み合わせを、重複なく、店舗・分類の順に表示してください。

## Q2-3-05 ★

sales の売上のあった日数を求めてください。

## Q2-3-06 ★★

customers の誕生年（`EXTRACT(year FROM birth_date)`）を重複なく表示し、行数を確かめてください。次に、`count(DISTINCT EXTRACT(year FROM birth_date))` で誕生年の種類の数を求め、行数と一致しない理由を説明してください。

## Q2-3-07 ★★

sales の店舗ごとに、品名の種類の数と、担当者の人数を求めてください。

## Q2-3-08 ★★

orders の顧客とステータスの組み合わせを、DISTINCT と GROUP BY の 2 通りで、顧客 id・ステータスの順に表示してください。

## Q2-3-09 ★★

orders から、顧客ごとの最新の注文（注文 id・注文日時・ステータス）を、1 顧客 1 行で、顧客 id の順に表示してください。

## Q2-3-10 ★★

products から、カテゴリ id ごとに最も安い商品（商品名・価格）を、1 カテゴリ 1 行で表示してください。

## Q2-3-11 ★★

sales の店舗ごとに、担当者の名前を重複なく、名前の順に「、」でつないだ文字列を求めてください。

## Q2-3-12 ★★

次の SQL を実行して結果を確かめ、エラーになる理由と直し方を説明してください。

```sql
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at
FROM orders
ORDER BY ordered_at DESC;
```

## Q2-3-13 ★★

次の SQL を実行して結果を確かめ、エラーになる理由を説明してください。

```sql
SELECT DISTINCT prefecture
FROM customers
ORDER BY registered_at;
```

## Q2-3-14 ★★★

Q2-3-09 の結果で、顧客 12 の最新の注文を確かめてください。そのうえで、顧客 12 の注文の一覧を注文日時の順に表示し、Q2-3-09 の SQL では、顧客 12 について残る行が決まらない理由を説明してください。最後に、同じ日時の注文があれば注文 id の大きい方が残るように、Q2-3-09 の SQL を直してください。

## Q2-3-15 ★★★

次の 2 つの SQL を実行し、結果を比べてください。そのうえで、1 つ目の SQL の `(customer_id)` の括弧に、どういう意味があるかを説明してください。

```sql
SELECT DISTINCT (customer_id), status
FROM orders
ORDER BY customer_id, status;
```

```sql
SELECT DISTINCT customer_id, status
FROM orders
ORDER BY customer_id, status;
```
