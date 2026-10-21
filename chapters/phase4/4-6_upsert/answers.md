# 4-6 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

解答は、`BEGIN;` 〜 `ROLLBACK;` をまとめて psql で実行したものです。

## Q4-6-01 ★

```sql
BEGIN;
INSERT INTO months (month) VALUES ('2026-06-01'), ('2026-07-01')
ON CONFLICT DO NOTHING;
SELECT month FROM months WHERE month >= '2026-06-01' ORDER BY month;
ROLLBACK;
```

実行結果:

```
BEGIN
INSERT 0 1
   month    
------------
 2026-06-01
 2026-07-01
(2 rows)

ROLLBACK
```

- `INSERT 0 1` なので、追加されたのは 1 行（2026-07-01）だけです。既にある 2026-06-01 は、衝突したので追加されていません。

## Q4-6-02 ★

```sql
BEGIN;
INSERT INTO months (month) VALUES ('2026-06-01'), ('2026-07-01');
SELECT 1;
ROLLBACK;
```

実行結果:

```
BEGIN
ERROR:  duplicate key value violates unique constraint "months_pkey"
DETAIL:  Key (month)=(2026-06-01) already exists.
ERROR:  current transaction is aborted, commands ignored until end of transaction block
ROLLBACK
```

- 2026-06-01 が主キーに違反するのでエラーになります。INSERT は 1 文全体が失敗するので、2026-07-01 も追加されていません（4-4 の Q4-4-02）。
- エラーの後の `SELECT 1` もエラーになっているのは、トランザクションがエラーの状態だからです（4-1 の Q4-1-02）。

## Q4-6-03 ★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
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

- 商品 2 は衝突したので、`SET stock = EXCLUDED.stock` で、取り込みデータの値（25）に更新されます。
- 商品 3 は衝突しないので、そのまま追加されます。

## Q4-6-04 ★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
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

INSERT 0 2
 product_id | stock 
------------+-------
          1 |    10
          2 |    25
          3 |    30
(3 rows)

ROLLBACK
```

- 1 回目と 2 回目の後の結果が同じです。2 回目は、商品 2 も 3 も衝突するので、どちらも同じ値で上書きされます。
- 在庫を「上書き」する取り込みは、何度実行しても同じ結果になります（冪等）。

## Q4-6-05 ★

```sql
BEGIN;
INSERT INTO stores (name, prefecture, opened_on)
VALUES ('渋谷店', '東京都', '2018-04-01')
ON CONFLICT DO NOTHING
RETURNING name;
ROLLBACK;
```

実行結果:

```
BEGIN
 name 
------
(0 rows)

INSERT 0 0
ROLLBACK
```

- 渋谷店は既にあるので追加されず、RETURNING は 0 行です（`INSERT 0 0`）。DO NOTHING で追加されなかった行は、RETURNING に出ません。
- stores の id は IDENTITY 列なので、この INSERT でもシーケンスは進みます（Q4-6-13）。reset.sql を実行すると元に戻ります。

## Q4-6-06 ★★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock AS w (product_id, stock)
VALUES (2, 5), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = w.stock + EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
INSERT INTO work_stock AS w (product_id, stock)
VALUES (2, 5), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = w.stock + EXCLUDED.stock;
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

INSERT 0 2
 product_id | stock 
------------+-------
          1 |    10
          2 |    30
          3 |    60
(3 rows)

ROLLBACK
```

- `w.stock` は既存の行の在庫、`EXCLUDED.stock` は取り込もうとした行の在庫です。INSERT の対象のテーブルに `AS w` で別名を付けています（公式ドキュメント「INSERT」）。
- 1 回目の後は、商品 2 が 25、商品 3 が 30 です。2 回目の後は、商品 2 が 30、商品 3 が 60 になり、実行するたびに在庫が増えます。
- 加算の UPSERT は冪等ではないので、同じデータを 2 回取り込むと在庫が二重に計上されます。取り込み処理を作り直しに強くしたいなら、上書き（Q4-6-04）の形にするか、取り込み済みのデータを記録して二重の取り込みを防ぎます。

## Q4-6-07 ★★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (1, 10), (2, 25)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock
WHERE work_stock.stock <> EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
INSERT 0 1
 product_id | stock 
------------+-------
          1 |    10
          2 |    25
(2 rows)

ROLLBACK
```

- `INSERT 0 1` なので、更新されたのは商品 2 の 1 行だけです。商品 1 は在庫数が同じなので、WHERE の条件に合わず、更新されていません。
- stock が NULL になりうる列なら、`<>` では NULL との比較が NULL になるので、`IS DISTINCT FROM`（1-3）を使います。

## Q4-6-08 ★★

```sql
BEGIN;
CREATE TABLE work_items (id integer, name text);
INSERT INTO work_items VALUES (1, 'A')
ON CONFLICT (id) DO NOTHING;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  there is no unique or exclusion constraint matching the ON CONFLICT specification
ROLLBACK
```

- id に一意制約（主キー・UNIQUE）がないので、「衝突」を判定する基準がなく、エラーになります。
- ON CONFLICT の衝突の対象には、一意制約か一意インデックスがある列を指定します（公式ドキュメント「INSERT」）。

## Q4-6-09 ★★

```sql
BEGIN;
CREATE TABLE work_stock (
    product_id integer,
    stock      integer NOT NULL,
    CONSTRAINT work_stock_pk PRIMARY KEY (product_id)
);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT ON CONSTRAINT work_stock_pk DO UPDATE SET stock = EXCLUDED.stock;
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

- 制約の名前で衝突の対象を指定しています（公式ドキュメント「INSERT」）。結果は Q4-6-03 と同じです。

## Q4-6-10 ★★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT DO UPDATE SET stock = EXCLUDED.stock;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
ERROR:  ON CONFLICT DO UPDATE requires inference specification or constraint name
LINE 3: ON CONFLICT DO UPDATE SET stock = EXCLUDED.stock;
        ^
HINT:  For example, ON CONFLICT (column_name).
ROLLBACK
```

- DO UPDATE では、衝突の対象を必ず指定します（公式ドキュメント「INSERT」）。DO NOTHING では省略できますが、DO UPDATE では「どの一意制約で衝突した行を更新するか」を決める必要があるためです。

## Q4-6-11 ★★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock
RETURNING product_id, old.stock AS old_stock, new.stock AS new_stock,
          CASE WHEN old.stock IS NULL THEN '追加' ELSE '更新' END AS 処理;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
 product_id | old_stock | new_stock | 処理 
------------+-----------+-----------+------
          2 |        20 |        25 | 更新
          3 |    (null) |        30 | 追加
(2 rows)

INSERT 0 2
ROLLBACK
```

- INSERT の old は通常 NULL ですが、ON CONFLICT DO UPDATE で衝突した行は、更新前の値が old に入ります（公式ドキュメント「Returning Data from Modified Rows」）。
- そのため、old が NULL なら追加された行、NULL でなければ更新された行と見分けられます。

## Q4-6-12 ★★★

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (2, 40)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
ERROR:  ON CONFLICT DO UPDATE command cannot affect row a second time
HINT:  Ensure that no rows proposed for insertion within the same command have duplicate constrained values.
ROLLBACK
```

- 1 つの INSERT の中で、既存の商品 2 の行を 2 回更新することになるので、エラーになります。ON CONFLICT DO UPDATE は、1 つの既存の行を 2 回以上変更できません（公式ドキュメント「INSERT」）。
- 直し方: 取り込むデータを、キーごとに 1 行にしてから UPSERT します。「後の行を採用する」には、行の順番を表す列が必要です。VALUES に順番の列を付け、DISTINCT ON（2-3）で商品ごとに最後の行を選びます。

```sql
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
SELECT DISTINCT ON (t.product_id) t.product_id, t.stock
FROM (VALUES (1, 2, 25), (2, 2, 40)) AS t (seq, product_id, stock)
ORDER BY t.product_id, t.seq DESC
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
INSERT 0 1
 product_id | stock 
------------+-------
          1 |    10
          2 |    40
(2 rows)

ROLLBACK
```

- 取り込みデータを INSERT ... SELECT で渡し、SELECT の中で重複を取り除いています。
- SQL の結果の行には、ORDER BY がなければ順序がありません（1-4）。「後の行」を決めるには、seq のような順番の列を、取り込むデータに持たせる必要があります。

## Q4-6-13 ★★★

```sql
BEGIN;
CREATE TABLE work_codes (
    id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text UNIQUE
);
INSERT INTO work_codes (code) VALUES ('A');
INSERT INTO work_codes (code) VALUES ('A') ON CONFLICT DO NOTHING;
INSERT INTO work_codes (code) VALUES ('B');
SELECT * FROM work_codes ORDER BY id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
INSERT 0 0
INSERT 0 1
 id | code 
----+------
  1 | A
  3 | B
(2 rows)

ROLLBACK
```

- 2 回目の INSERT は衝突して追加されませんでしたが（`INSERT 0 0`）、id の 2 は消費されています。
- ON CONFLICT 付きの INSERT は、衝突を判定する前に、追加する行（nextval で採番した id を含む）を作ります。そのため、衝突して追加しなかった行も、番号を使ってしまいます（公式ドキュメント「Sequence Manipulation Functions」）。
- 取り込みを何度も実行すると、id に大きな抜けができることがあります。id は行を識別するための値で、連番であることに意味を持たせないようにします（4-3 の 5 節）。
