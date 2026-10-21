# 4-5 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。サンプルのテーブルを変更する問題は、`BEGIN;` 〜 `ROLLBACK;` の中で実行してください（4-4 の README の 1 節）。自分で作るテーブルは `work_` で始め、最後に DROP TABLE で削除してください。

## Q4-5-01 ★

id（bigint、`GENERATED ALWAYS AS IDENTITY`、主キー）と name（text）の 2 列を持つテーブル work_members を作り、id を省略して 1 行を追加し、採番された id を RETURNING で受け取ってください。

## Q4-5-02 ★

Q4-5-01 の work_members に、1 つの INSERT で 3 行を追加し、採番された id と name を RETURNING で受け取ってください。

## Q4-5-03 ★

商品 23 の価格を 10 円上げ、更新した後の id・商品名・価格を RETURNING で受け取ってください。

## Q4-5-04 ★

注文 60 の明細を削除し、削除した明細のすべての列を RETURNING で受け取ってください。

## Q4-5-05 ★

存在しない商品（id が 999）の価格を 100 にする UPDATE に RETURNING を付けて実行し、何が返るかを確かめてください。

## Q4-5-06 ★★

飲料（category_id が 9）の商品の価格を 10% 上げ（円未満は四捨五入）、商品名・改定前の価格・改定後の価格・差額を、1 つの UPDATE の RETURNING で受け取ってください。

## Q4-5-07 ★★

注文 60 の明細を削除し、RETURNING で `old.quantity` と `new.quantity` を受け取ってください。new の値がどうなるかを確かめ、その理由を説明してください。

## Q4-5-08 ★★

months に 2026-07-01 の行を追加し、RETURNING で `old.month` と `new.month` を受け取ってください。old の値がどうなるかを確かめてください。

## Q4-5-09 ★★

Q4-5-06 の UPDATE を、`RETURNING WITH (OLD AS 前, NEW AS 後)` を使って、別名で書き直してください。

## Q4-5-10 ★★

商品 7 の在庫を 3 減らし、商品名・減らした後の在庫と、減らした後の在庫が 5 未満なら「要発注」、5 以上なら「十分」と表示する列（列名は「状態」）を、RETURNING で受け取ってください。

## Q4-5-11 ★★★

月（date）と注文件数（integer）の 2 列を持つテーブル work_monthly_orders を作り、INSERT ... SELECT で 2026 年の月ごとの注文件数を追加してください。そのとき、RETURNING で、追加した行のうち注文件数が 5 件以上の月だけを受け取ることはできるかを試し、どうすればよいかを考えてください。

## Q4-5-12 ★★★

「在庫が足りるときだけ在庫を減らす」処理を、次の形の 1 つの UPDATE で書きます。商品 7（在庫 5）から 2 個、商品 3（在庫 0）から 2 個を、それぞれ減らしてみて、RETURNING の結果の違いを確かめてください。そのうえで、アプリがこの結果をどう使えるかを説明してください。

```sql
UPDATE products SET stock = stock - 2
WHERE id = ? AND stock >= 2
RETURNING id, old.stock AS 変更前, new.stock AS 変更後;
```
