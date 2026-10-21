# 4-6 UPSERT（INSERT ... ON CONFLICT）

## 学習目標

- `ON CONFLICT DO NOTHING` で、重複する行を追加しないようにできる
- `ON CONFLICT DO UPDATE` と EXCLUDED で、「なければ追加、あれば更新」を 1 文で書ける
- 衝突の対象（一意制約）を指定できる
- 何度実行しても同じ結果になる取り込み処理を書ける

進め方は、4-1 の「この Phase の進め方」と同じです。

## 1. ON CONFLICT とは

INSERT で、一意制約（主キーや UNIQUE）に違反する行を追加しようとするとエラーになります（4-2）。`ON CONFLICT` を付けると、違反（衝突）したときに、エラーの代わりに別の動作をさせられます。この動作は、「UPDATE または INSERT」を略して UPSERT とも呼ばれます（公式ドキュメント「INSERT」）。

- `ON CONFLICT DO NOTHING`: 衝突した行は追加しない
- `ON CONFLICT (列) DO UPDATE SET ...`: 衝突した既存の行を更新する

ON CONFLICT は PostgreSQL の拡張です。SQL 標準に沿った書き方がよければ MERGE を使うよう、公式ドキュメントに書かれています（「INSERT」の Compatibility）。

## 2. DO NOTHING

```sql
BEGIN;
INSERT INTO months (month) VALUES ('2026-06-01'), ('2026-07-01')
ON CONFLICT DO NOTHING;
SELECT count(*) FROM months;
ROLLBACK;
```

実行結果:

```
BEGIN
INSERT 0 1
 count 
-------
    19
(1 row)

ROLLBACK
```

- 2026-06-01 は既にあるので追加されず、2026-07-01 だけが追加されます（`INSERT 0 1`）。
- DO NOTHING では、衝突の対象（どの一意制約か）を省略できます。省略すると、すべての一意制約での衝突が対象になります（公式ドキュメント「INSERT」）。

## 3. DO UPDATE と EXCLUDED

在庫の取り込みを例にします。取り込むデータは「商品 id と在庫数」で、既にある商品は在庫数を上書きし、ない商品は追加します。

```sql
BEGIN;
CREATE TABLE work_stock (
    product_id integer PRIMARY KEY,
    stock      integer NOT NULL
);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
INSERT 0 2
 product_id | stock 
------------+-------
          1 |    10
          2 |    25
          3 |    30
(3 rows)

ROLLBACK
```

- 商品 2 は既にあるので、在庫が 20 から 25 に更新されました。商品 3 はなかったので、追加されました。
- `EXCLUDED` は、追加しようとして衝突した行（取り込むデータの行）を表す特別な名前です。既存の行は、テーブル名（または別名）で参照します（公式ドキュメント「INSERT」）。
- DO UPDATE では、衝突の対象（`(product_id)`）を必ず書きます（同上）。
- `INSERT 0 2` の 2 は、追加した行と更新した行を合わせた数です。

## 4. 何度実行しても同じ結果にする

3 節の取り込みは、同じデータで何度実行しても、結果が同じになります（在庫を「上書き」しているため）。このような性質を冪等（べきとう）といいます。

- 取り込み処理が途中で失敗して、もう一度実行することはよくあります。冪等にしておけば、やり直しても結果がずれません。
- 在庫を「加算」する書き方（`stock = work_stock.stock + EXCLUDED.stock`）は、実行するたびに在庫が増えるので冪等ではありません（演習の Q4-6-06）。

## 5. DO UPDATE の WHERE

DO UPDATE に WHERE を付けると、条件に合うときだけ更新します（公式ドキュメント「INSERT」）。

```sql
BEGIN;
CREATE TABLE work_stock (
    product_id integer PRIMARY KEY,
    stock      integer NOT NULL
);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (1, 10), (2, 25)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock
WHERE work_stock.stock <> EXCLUDED.stock;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
INSERT 0 1
ROLLBACK
```

- 商品 1 は値が同じ（10）なので更新されず、商品 2 だけが更新されました（`INSERT 0 1`）。
- 値が変わらない行を更新しないので、「実際に変わった行の数」が分かります。

## 6. 衝突の対象には一意制約が必要

`ON CONFLICT (列)` の列には、一意制約（主キー・UNIQUE）か一意インデックスが必要です。ないとエラーになります（演習の Q4-6-08）。

- 制約の名前で指定することもできます: `ON CONFLICT ON CONSTRAINT 制約名`（公式ドキュメント「INSERT」）。

## 7. 注意点

- 1 つの INSERT の中に、同じキーの行が 2 つあると、DO UPDATE は同じ既存の行を 2 回更新することになり、エラーになります（公式ドキュメント「INSERT」。演習の Q4-6-12）。
- 衝突して追加されなかった行も、IDENTITY 列の番号は消費されます。衝突を判定する前に、追加する行を作るために nextval が呼ばれるからです（公式ドキュメント「Sequence Manipulation Functions」。演習の Q4-6-13）。

## まとめ

- `ON CONFLICT DO NOTHING` は、衝突した行を追加しない。対象を省略できる
- `ON CONFLICT (列) DO UPDATE SET 列 = EXCLUDED.列` で、「なければ追加、あれば更新」。対象の列には一意制約が必要
- EXCLUDED は取り込もうとした行、テーブル名は既存の行
- 上書きの UPSERT は何度実行しても同じ結果（冪等）。加算の UPSERT は冪等ではない
- DO UPDATE の WHERE で、条件に合うときだけ更新できる
- 1 つの INSERT に同じキーを 2 回入れない。衝突しても番号は消費される
- ON CONFLICT は PostgreSQL の拡張（標準に沿うなら MERGE）

## 参照した公式ドキュメント

- INSERT（ON CONFLICT、conflict_target、EXCLUDED、DO UPDATE の WHERE、ON CONSTRAINT、同じ行を 2 回更新できないこと、Compatibility）
  https://www.postgresql.org/docs/18/sql-insert.html
- Sequence Manipulation Functions（ON CONFLICT でも nextval が呼ばれること）
  https://www.postgresql.org/docs/18/functions-sequence.html
