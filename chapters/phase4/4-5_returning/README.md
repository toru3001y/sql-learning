# 4-5 RETURNING

## 学習目標

- INSERT / UPDATE / DELETE の RETURNING で、変更した行の値を受け取れる
- INSERT で採番された id を、RETURNING で受け取れる
- PostgreSQL 18 の OLD / NEW で、変更の前と後の値を 1 文で受け取れる
- RETURNING が 0 行を返す場合を、アプリの処理に使える

進め方は、4-1 の「この Phase の進め方」と同じです。

## 1. RETURNING

INSERT・UPDATE・DELETE の最後に `RETURNING 列, ...` を書くと、変更した行の値が、SELECT と同じような結果として返ります。変更した行を探すために、もう一度 SELECT する必要がなくなります（公式ドキュメント「Returning Data from Modified Rows」）。

- RETURNING に書けるものは、SELECT の出力の列と同じです。列名・式・`*` を書けます（同上）。
- RETURNING は PostgreSQL の拡張です（公式ドキュメント「INSERT」「UPDATE」「DELETE」の Compatibility）。

| コマンド | RETURNING が返す値（既定） |
|---|---|
| INSERT | 追加した行 |
| UPDATE | 更新した**後**の行 |
| DELETE | 削除した行 |

（公式ドキュメント「Returning Data from Modified Rows」）

```sql
BEGIN;
UPDATE products SET price = price + 10 WHERE id = 23
RETURNING id, name, price;
ROLLBACK;
```

実行結果:

```
BEGIN
 id |           name           | price 
----+--------------------------+-------
 23 | 果汁100%オレンジジュース |   190
(1 row)

UPDATE 1
ROLLBACK
```

- UPDATE の RETURNING の price は、更新した後の値（190）です。

## 2. 採番された id を受け取る

INSERT で id を省略すると、IDENTITY 列に番号が採番されます（4-3）。RETURNING で、その番号を受け取れます。

```sql
BEGIN;
CREATE TABLE work_members (
    id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text NOT NULL
);
INSERT INTO work_members (name) VALUES ('山田'), ('鈴木')
RETURNING id, name;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
 id | name 
----+------
  1 | 山田
  2 | 鈴木
(2 rows)

INSERT 0 2
ROLLBACK
```

- 追加した行を、採番された id とともに受け取れます。
- 4-3 の currval でも採番された値は分かりますが、複数行を追加したときは最後の値しか分かりません。RETURNING なら、すべての行の id が分かります。
- アプリ（Java）から INSERT して、採番された id を受け取る方法は、Phase 10 で扱います。

## 3. DELETE の RETURNING

```sql
BEGIN;
DELETE FROM order_items WHERE order_id = 60
RETURNING *;
ROLLBACK;
```

実行結果:

```
BEGIN
 order_id | line_no | product_id | quantity | unit_price 
----------+---------+------------+----------+------------
       60 |       1 |          7 |        2 |       7980
(1 row)

DELETE 1
ROLLBACK
```

- 削除した行の内容が返ります。削除した行を記録（ログ）に残すときなどに使えます。

## 4. OLD と NEW（PostgreSQL 18）

PostgreSQL 18 から、RETURNING で `old.列` と `new.列` を書いて、変更の前と後の値を明示的に受け取れるようになりました（公式ドキュメント「Returning Data from Modified Rows」。PostgreSQL 18 のリリースノートに、新機能として記載されています）。

```sql
BEGIN;
UPDATE products SET price = round(price * 1.1)
WHERE category_id = 9
RETURNING name, old.price AS 改定前, new.price AS 改定後, new.price - old.price AS 差額;
ROLLBACK;
```

実行結果:

```
BEGIN
           name            | 改定前 | 改定後 | 差額 
---------------------------+--------+--------+------
 果汁100%オレンジジュース  |    180 |    198 |   18
 緑茶 500ml                |    150 |    165 |   15
 ドリップコーヒー 10袋     |    980 |   1078 |   98
 ミネラルウォーター 2L 6本 |   1080 |   1188 |  108
 エナジードリンク 250ml    |    220 |    242 |   22
 炭酸水 500ml 24本         |   2380 |   2618 |  238
(6 rows)

UPDATE 6
ROLLBACK
```

- 1 つの UPDATE で、価格改定の前と後の値を並べて受け取れます。17 までは、更新の前に SELECT しておく必要がありました。
- `new.price` は、単に `price` と書くのと同じ意味です。意味をはっきりさせるために new を付けています（公式ドキュメント「Returning Data from Modified Rows」）。
- INSERT では old の値が、DELETE では new の値が、通常は NULL になります（同上。演習の Q4-5-07・08）。

old と new に別名を付けることもできます（公式ドキュメント「INSERT」の output_alias）。

```sql
BEGIN;
UPDATE products SET stock = stock - 1 WHERE id = 7
RETURNING WITH (OLD AS 前, NEW AS 後) 前.stock AS 変更前, 後.stock AS 変更後;
ROLLBACK;
```

実行結果:

```
BEGIN
 変更前 | 変更後 
--------+--------
      5 |      4
(1 row)

UPDATE 1
ROLLBACK
```

## 5. RETURNING が 0 行のとき

WHERE に合う行がなければ、何も変更されず、RETURNING も 0 行を返します。アプリでは、「0 行が返った」ことで、変更できなかったことを判定できます。

```sql
BEGIN;
UPDATE products SET stock = stock - 2
WHERE id = 3 AND stock >= 2
RETURNING id, stock;
ROLLBACK;
```

実行結果:

```
BEGIN
 id | stock 
----+-------
(0 rows)

UPDATE 0
ROLLBACK
```

- 商品 3 は在庫が 0 なので、`stock >= 2` の条件に合わず、更新されません（`UPDATE 0`）。在庫が足りるときだけ減らす処理になっています（演習の Q4-5-12）。
- 複数の利用者が同時に在庫を減らす場合の注意は、Phase 6 で扱います。

## まとめ

- RETURNING で、変更した行の値を受け取れる（PostgreSQL の拡張）。UPDATE は更新後、DELETE は削除した行
- INSERT の RETURNING で、採番された id を受け取れる
- PostgreSQL 18 では `old.列` / `new.列` で変更の前後の値を受け取れる。`RETURNING WITH (OLD AS 別名, NEW AS 別名)` で別名も付けられる
- 条件に合う行がなければ、RETURNING は 0 行

## 参照した公式ドキュメント

- Returning Data from Modified Rows（RETURNING が返す値、old / new）
  https://www.postgresql.org/docs/18/dml-returning.html
- INSERT（RETURNING の構文と output_alias、RETURNING が PostgreSQL の拡張であること）
  https://www.postgresql.org/docs/18/sql-insert.html
- UPDATE / DELETE の Compatibility（RETURNING が PostgreSQL の拡張であること）
  https://www.postgresql.org/docs/18/sql-update.html
  https://www.postgresql.org/docs/18/sql-delete.html
- Release 18（RETURNING の OLD / NEW が新機能であること）
  https://www.postgresql.org/docs/18/release-18.html
- WITH Queries の Data-Modifying Statements in WITH（WITH 句に RETURNING 付きの変更を書けること。解答の Q4-5-11 で使用）
  https://www.postgresql.org/docs/18/queries-with.html
