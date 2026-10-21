# 3-6 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。テーブルの列と関係は [サンプルのテーブル](../../sample-tables.md) を参照してください。列名の指定がない問題では、別名は自由に付けてかまいません。並び順の指定がない問題では、行の順序は `answers.md` と違っていてもかまいません。

「2025 年前半」は注文日時が 2025-07-01 より前、「2026 年」は注文日時が 2026-01-01 以降とします。

## Q3-6-01 ★

2025 年前半に注文した顧客と、2026 年に注文した顧客を合わせた顧客 id の一覧を、重複なく、顧客 id の順に表示してください。

## Q3-6-02 ★

2025 年前半と 2026 年の両方に注文した顧客の id を、顧客 id の順に表示してください。

## Q3-6-03 ★

2026 年に注文したが、2025 年前半には注文していない顧客の id を、顧客 id の順に表示してください。

## Q3-6-04 ★

Q3-6-01 を UNION ALL に変えて実行し、行数の違いを確かめてください。そのうえで、違いの理由を説明してください。

## Q3-6-05 ★

stores と customers に出てくる都道府県を、重複なく、都道府県の順に表示してください。

## Q3-6-06 ★

stores の店舗名と、sales に出てくる店舗名を合わせた一覧を、重複なく表示してください。

## Q3-6-07 ★

VALUES を使って、次の 3 行 2 列の表（列名は code と label）を表示してください。

| code | label |
|---|---|
| cash | 現金 |
| card | カード |
| qr | QR決済 |

## Q3-6-08 ★

次の SQL を実行して結果を確かめ、エラーになる理由を説明してください。

```sql
SELECT id, name FROM customers
UNION
SELECT id FROM products;
```

## Q3-6-09 ★★

次の SQL を実行して結果を確かめ、エラーになる理由と、UNION できるようにする方法を説明してください。

```sql
SELECT id FROM customers
UNION
SELECT name FROM products;
```

## Q3-6-10 ★★

次の SQL は、2025 年前半の注文と 2026 年の注文の顧客 id を合わせて並べようとしたものです。実行して結果を確かめ、エラーになる理由と直し方を説明してください。

```sql
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01' ORDER BY customer_id
UNION
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01';
```

## Q3-6-11 ★★

次の SQL を実行し、結果の列名がどうなるかを確かめてください。

```sql
SELECT id AS 顧客id, name AS 名前 FROM customers WHERE id <= 2
UNION ALL
SELECT id, name FROM products WHERE id <= 2;
```

## Q3-6-12 ★★

一度も売れていない商品の id を、EXCEPT を使って求めてください。3-5 の Q3-5-03（NOT EXISTS）と結果を比べてください。

## Q3-6-13 ★★

stores と sales の店舗名を突き合わせ、「片方にしかない店舗名」を、どちらにあるか（列名は「ある場所」。「店舗マスタだけ」または「売上だけ」）とともに表示してください。EXCEPT と UNION ALL を使います（3-2 の Q3-2-25 は FULL JOIN で解きました）。

## Q3-6-14 ★★

sales の id が 1〜10 の行について、id・支払い方法と、支払い方法の日本語名を表示してください。日本語名は、Q3-6-07 の VALUES の表と JOIN して求めます。

## Q3-6-15 ★★

2026-04〜2026-06 の月ごとに、orders の注文件数と sales の売上件数を、次のような 1 つの表で表示してください（月・種類の順に並べます）。

| 月 | 種類 | 件数 |
|---|---|---|
| 2026-04 | 注文 | … |
| 2026-04 | 売上 | … |
| … | … | … |

## Q3-6-16 ★★

次の 2 つの SQL を実行して、結果を比べてください。そのうえで、結果が違う理由を説明してください。

```sql
SELECT prefecture FROM stores
UNION
SELECT prefecture FROM customers WHERE id <= 5
INTERSECT
SELECT prefecture FROM customers WHERE id BETWEEN 11 AND 15
ORDER BY prefecture;
```

```sql
(SELECT prefecture FROM stores
 UNION
 SELECT prefecture FROM customers WHERE id <= 5)
INTERSECT
SELECT prefecture FROM customers WHERE id BETWEEN 11 AND 15
ORDER BY prefecture;
```

## Q3-6-17 ★★★

orders の customer_id について、「すべての注文の customer_id」から「キャンセルの注文の customer_id」を EXCEPT ALL で引き、残った行を顧客ごとに数えてください。そのうえで、EXCEPT（ALL なし）で引いた場合と何が違うかを説明してください。

## Q3-6-18 ★★★

最も価格の高い商品 1 つと、最も価格の安い商品 1 つを、1 つの結果に並べて表示してください（列は 商品名・価格・区分。区分は「最高」または「最安」）。それぞれの問い合わせに ORDER BY と LIMIT を使います。

## Q3-6-19 ★★★

誰も紹介していない顧客の id を、EXCEPT を使って求めてください（`customers の id` から `customers の referrer_id` を引きます）。そのうえで、3-5 の Q3-5-10（NOT IN）では 0 行だったのに、EXCEPT では正しく求められる理由を説明してください。

## Q3-6-20 ★★★

VALUES で 2026-04-01・2026-05-01・2026-06-01 の 3 つの月の表を作り、その表を左にして sales を LEFT JOIN して、月ごとの新宿店の売上件数を表示してください（months テーブルは使いません）。売上がない月は 0 と表示します。
