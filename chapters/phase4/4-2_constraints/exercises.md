# 4-2 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。自分で作るテーブルは `work_` で始め、問題を解き終えたら DROP TABLE で削除してください。サンプルのテーブルを変更する問題は、`BEGIN;` 〜 `ROLLBACK;` の中で実行してください（4-1 の README の「この Phase の進め方」）。

## Q4-2-01 ★

id（integer、NOT NULL）と name（text、NOT NULL）の 2 列を持つテーブル work_members を作り、name を省略した行を追加してください。エラーメッセージのどこから、どの列の NOT NULL に違反したかが分かるかを答えてください。

## Q4-2-02 ★

email（text、UNIQUE）の列を持つテーブル work_members を作り、同じメールアドレスの行を 2 回追加してください。エラーメッセージに出る制約の名前を確かめてください。

## Q4-2-03 ★

order_id（integer）と quantity（integer）の 2 列を持ち、数量が 0 以下の明細を拒否するテーブル work_order_items を作ってください。数量 1・0・-1 の行を追加して、どれがエラーになるかを確かめてください。

## Q4-2-04 ★

id（integer、PRIMARY KEY）と name（text）の 2 列を持つテーブル work_members を作り、次の 2 つを試してください。それぞれエラーになる理由を説明してください。

1. 同じ id の行を 2 回追加する
2. id に NULL を指定した行を追加する

## Q4-2-05 ★

work_categories（id が PRIMARY KEY）と、それを参照する work_items（category_id が work_categories の id を参照する外部キー）を作ってください。存在するカテゴリを参照する行と、存在しないカテゴリを参照する行を追加して、結果を確かめてください。

## Q4-2-06 ★

サンプルの order_items に、数量が 0 の明細を追加しようとして、どの制約に違反するかを確かめてください。`BEGIN;` 〜 `ROLLBACK;` の中で実行します。

```sql
BEGIN;
INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price)
VALUES (1, 9, 1, 0, 1000);
ROLLBACK;
```

## Q4-2-07 ★★

code（text、UNIQUE）の列を持つテーブルに、code が NULL の行を 2 行追加できるかを確かめてください。次に、`UNIQUE NULLS NOT DISTINCT` にした場合と比べてください。

## Q4-2-08 ★★

price（integer、`CHECK (price >= 0)`）の列を持つテーブルに、price が NULL の行を追加できるかを確かめ、その理由を説明してください。そのうえで、NULL も入れられないようにしてください。

## Q4-2-09 ★★

order_id と line_no の組み合わせを主キーにしたテーブル work_order_lines を作り、次の 3 行を順に追加して、どれがエラーになるかを確かめてください。

- (1, 1)
- (1, 2)
- (1, 1)

## Q4-2-10 ★★

サンプルの customers から顧客 1 を削除しようとして、エラーを確かめてください（`BEGIN;` 〜 `ROLLBACK;` の中で実行します）。そのうえで、顧客 20（注文も紹介もない顧客）なら削除できることを確かめてください。

## Q4-2-11 ★★

price（integer）に、名前 `price_must_be_positive` の CHECK 制約（0 より大きい）を付けたテーブル work_prices を作り、price が 0 の行を追加して、エラーメッセージを確かめてください。名前を付けなかった場合のエラーメッセージとも比べてください。

## Q4-2-12 ★★

price（integer）と discount（integer）の 2 列を持ち、次の 2 つの規則を CHECK 制約で守るテーブル work_discounts を作ってください。規則に違反する行を追加して、エラーを確かめてください。

- discount は 0 以上
- discount は price 以下

## Q4-2-13 ★★★

customers を参照する外部キーを持つテーブル work_reviews を作った状態で、reset.sql と同じ次の DROP を実行するとどうなるかを確かめてください（`BEGIN;` 〜 `ROLLBACK;` の中で実行します）。

```sql
DROP TABLE order_items, orders, products, categories, customers, sales, stores, price_ranges, months, product_specs, app_events;
```

そのうえで、この状態で reset.sql を実行するとどうなるか、どうすれば reset.sql を実行できるかを説明してください。

## Q4-2-14 ★★★

次の規則を満たすテーブル work_sales を、制約を使って作ってください。そのうえで、規則ごとに違反する行を 1 つずつ追加して、それぞれ正しい制約でエラーになることを確かめてください。

- id: 主キー
- sold_on: 必須
- quantity: 必須、1 以上
- unit_price: 必須、0 以上
- payment: 必須、'cash'・'card'・'qr' のどれか
- discount: 任意。記録する場合は 0 以上で、`quantity * unit_price` 以下
