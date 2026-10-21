# 4-4 INSERT / UPDATE / DELETE

## 学習目標

- INSERT で、1 行・複数行・問い合わせの結果を追加できる
- UPDATE で、式や他のテーブルの値を使って行を更新できる
- DELETE で、条件や他のテーブルの値を使って行を削除できる
- 変更の前に、対象の行と件数を確認する手順を身に付ける
- 外部キーがあるときに、削除の順序を決められる

進め方は、4-1 の「この Phase の進め方」と同じです。この章ではサンプルのテーブルを変更するので、**必ず `BEGIN;` 〜 `ROLLBACK;` の中で**試してください。

## 1. 変更の前に確認する手順

UPDATE と DELETE は、WHERE に合うすべての行を変更します。WHERE を書き忘れると、テーブルのすべての行が変わります（公式ドキュメント「Updating Data」「Deleting Data」）。A5M2 では `BEGIN;` を実行しなければ変更がすぐに確定するので（0-4）、次の手順を習慣にします。

1. 変更する行を、**同じ WHERE の SELECT** で表示し、件数を確かめる
2. `BEGIN;`
3. UPDATE / DELETE を実行し、表示された件数（`UPDATE 1` など）が 1 の件数と同じかを確かめる
4. SELECT で、変更後の値を確かめる
5. 問題がなければ `COMMIT;`（この教材の演習では `ROLLBACK;`）

```sql
SELECT id, name, stock FROM products WHERE id = 30;
```

実行結果:

```
 id |           name           | stock 
----+--------------------------+-------
 30 | キーボード用パームレスト |    35
(1 row)
```

```sql
BEGIN;
UPDATE products SET stock = 50 WHERE id = 30;
SELECT id, name, stock FROM products WHERE id = 30;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 1
 id |           name           | stock 
----+--------------------------+-------
 30 | キーボード用パームレスト |    50
(1 row)

ROLLBACK
```

- `UPDATE 1` は、1 行を更新したという psql の表示です。A5M2 でも、更新した行数が表示されます。
- ROLLBACK したので、stock は 35 のままです。

## 2. INSERT

```sql
BEGIN;
INSERT INTO months (month) VALUES ('2026-07-01'), ('2026-08-01');
SELECT count(*) FROM months;
ROLLBACK;
```

実行結果:

```
BEGIN
INSERT 0 2
 count 
-------
    20
(1 row)

ROLLBACK
```

- 列の一覧（`(month)`）を書き、VALUES に値を並べます。`( ... ), ( ... )` と並べると、複数行を 1 文で追加できます（公式ドキュメント「Inserting Data」）。
- 列の一覧は省略できますが、テーブルの列の順序に依存するので、常に書くのがよいとされています（同上）。
- 省略した列には DEFAULT の値（なければ NULL）が入ります（4-1）。IDENTITY 列の id も、省略すれば採番されます（4-3）。

### INSERT ... SELECT

VALUES の代わりに SELECT を書くと、問い合わせの結果を追加できます（公式ドキュメント「Inserting Data」）。

```sql
BEGIN;
CREATE TABLE work_monthly_orders (
    month  date PRIMARY KEY,
    orders integer NOT NULL
);
INSERT INTO work_monthly_orders (month, orders)
SELECT date_trunc('month', ordered_at)::date, count(*)
FROM orders
WHERE ordered_at >= '2026-04-01'
GROUP BY date_trunc('month', ordered_at)::date;
SELECT * FROM work_monthly_orders ORDER BY month;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 3
   month    | orders 
------------+--------
 2026-04-01 |      4
 2026-05-01 |      5
 2026-06-01 |      6
(3 rows)

ROLLBACK
```

- SELECT の列の数と型を、INSERT の列の一覧に合わせます。

## 3. UPDATE

```sql
UPDATE テーブル SET 列 = 式, 列 = 式, ... WHERE 条件;
```

- SET の式には、その行の今の値を使えます（`price = price + 10` など）（公式ドキュメント「Updating Data」）。
- 複数の列を 1 文で更新できます。

```sql
BEGIN;
UPDATE orders
SET status = 'shipped', shipped_at = '2026-07-01 10:00+09'
WHERE id = 60;
SELECT id, status, shipped_at FROM orders WHERE id = 60;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 1
 id | status  |       shipped_at       
----+---------+------------------------
 60 | shipped | 2026-07-01 10:00:00+09
(1 row)

ROLLBACK
```

### 他のテーブルの値で更新する（UPDATE ... FROM）

FROM に別のテーブルを書くと、結合した相手の値で更新できます。UPDATE の FROM は PostgreSQL の拡張です（公式ドキュメント「UPDATE」。Compatibility には、他のデータベースの FROM とは解釈が違うので移植するときは注意するよう書かれています）。

```sql
BEGIN;
UPDATE order_items AS oi
SET unit_price = p.price
FROM products AS p
WHERE p.id = oi.product_id
  AND oi.order_id = 3;
SELECT oi.order_id, oi.product_id, oi.unit_price FROM order_items AS oi WHERE oi.order_id = 3;
ROLLBACK;
```

実行結果:

```
BEGIN
UPDATE 1
 order_id | product_id | unit_price 
----------+------------+------------
        3 |          1 |      24800
(1 row)

ROLLBACK
```

- 注文 3 の明細の単価を、商品の現在の価格に合わせています。
- 更新する 1 行に、相手の行が 2 行以上結合される場合、どの行の値で更新されるかは予測できません（公式ドキュメント「UPDATE」）。相手の行が 1 行に決まる条件（主キーでの結合など）で書きます（演習の Q4-4-15）。

## 4. DELETE

```sql
BEGIN;
DELETE FROM order_items WHERE order_id = 60;
SELECT count(*) FROM order_items WHERE order_id = 60;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 1
 count 
-------
     0
(1 row)

ROLLBACK
```

他のテーブルの値を条件にして削除する方法は 2 つあります（公式ドキュメント「DELETE」）。

- サブクエリ: `DELETE FROM order_items WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled')`
- USING: `DELETE FROM order_items AS oi USING orders AS o WHERE o.id = oi.order_id AND o.status = 'cancelled'`

USING は PostgreSQL の拡張です（公式ドキュメント「DELETE」の Compatibility）。演習の Q4-4-07 で、両方の書き方を試します。

## 5. 外部キーがあるときの削除の順序

参照されている行は、参照している行が残っている限り削除できません（4-2）。削除するときは、参照している側（子）から先に削除します。

```sql
BEGIN;
DELETE FROM orders WHERE id = 60;
ROLLBACK;
```

実行結果:

```
BEGIN
ERROR:  update or delete on table "orders" violates foreign key constraint "order_items_order_id_fkey" on table "order_items"
DETAIL:  Key (id)=(60) is still referenced from table "order_items".
ROLLBACK
```

```sql
BEGIN;
DELETE FROM order_items WHERE order_id = 60;
DELETE FROM orders WHERE id = 60;
SELECT count(*) FROM orders;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 1
DELETE 1
 count 
-------
    59
(1 row)

ROLLBACK
```

- 注文 60 は明細から参照されているので、先に order_items の行を削除してから、orders の行を削除します。
- 追加するときは逆で、参照される側（親）を先に追加します（4-2 の Q4-2-05）。

## まとめ

- 変更の前に、同じ WHERE の SELECT で対象と件数を確かめ、`BEGIN;` の中で変更して、件数と結果を確かめる
- INSERT は列の一覧を書く。VALUES を並べれば複数行、SELECT を書けば問い合わせの結果を追加できる
- UPDATE の SET には今の値を使った式を書ける。FROM で他のテーブルの値を使うときは、相手が 1 行に決まるように結合する
- DELETE で他のテーブルを使うときは、サブクエリか USING
- WHERE を忘れると全行が変わる
- 外部キーがあるときは、子から削除し、親から追加する

## 参照した公式ドキュメント

- Inserting Data（複数行の VALUES、INSERT ... SELECT、列の一覧を書くこと、省略した列の値）
  https://www.postgresql.org/docs/18/dml-insert.html
- Updating Data（SET の式で今の値を使えること、WHERE がなければ全行を更新すること）
  https://www.postgresql.org/docs/18/dml-update.html
- Deleting Data（WHERE がなければ全行を削除すること）
  https://www.postgresql.org/docs/18/dml-delete.html
- UPDATE（FROM 句、相手の行が複数あるときの注意、FROM が PostgreSQL の拡張であること）
  https://www.postgresql.org/docs/18/sql-update.html
- DELETE（他のテーブルを使う 2 つの方法: サブクエリと USING、USING が PostgreSQL の拡張であること）
  https://www.postgresql.org/docs/18/sql-delete.html
- Value Storage（列に値を入れるときの型変換。解答の Q4-4-10 で使用）
  https://www.postgresql.org/docs/18/typeconv-query.html
