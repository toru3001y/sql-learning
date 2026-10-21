# 4-7 ALTER TABLE によるスキーマ変更

## 学習目標

- 既存のテーブルに、列を追加・削除し、名前を変えられる
- 列の DEFAULT と型を変更できる
- 制約を追加・削除できる。既存のデータが制約に違反しているときに、追加が失敗する理由を説明できる
- 既存データのあるテーブルに、NOT NULL の列を追加する手順を組み立てられる

進め方は、4-1 の「この Phase の進め方」と同じです。この章では、サンプルのテーブルは変更せず、`work_` のテーブルを変更します。

## 1. 練習用のテーブル

ALTER TABLE は、既存のテーブルの定義（構造）を変更するコマンドです。データが入っているテーブルや、ほかのオブジェクトから参照されているテーブルは、作り直すのが大変なので、ALTER TABLE で変更します（公式ドキュメント「Modifying Tables」）。

この章では、customers の一部の列を写したテーブル work_members を使います。既存のデータがある状態を再現するため、INSERT ... SELECT（4-4）で 20 行を入れておきます。

```sql
CREATE TABLE work_members (
    id         bigint PRIMARY KEY,
    name       text NOT NULL,
    prefecture text NOT NULL
);
INSERT INTO work_members (id, name, prefecture)
SELECT id, name, prefecture FROM customers;
```

以下の例は、どれもこのテーブルを作ってから実行しています。

## 2. 列の追加

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN phone text;
ALTER TABLE work_members ADD COLUMN status text DEFAULT 'active';
SELECT * FROM work_members WHERE id <= 3 ORDER BY id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
ALTER TABLE
 id |   name    | prefecture | phone  | status 
----+-----------+------------+--------+--------
  1 | 山田 太郎 | 東京都     | (null) | active
  2 | 鈴木 花子 | 東京都     | (null) | active
  3 | 佐藤 健   | 大阪府     | (null) | active
(3 rows)

ROLLBACK
```

- 追加した列には、既存の行も含めて DEFAULT の値が入ります。DEFAULT を指定しなければ NULL です（公式ドキュメント「Modifying Tables」）。
- 列の追加と同時に、制約も付けられます。CREATE TABLE で列に書けるものは、すべて書けます。ただし、DEFAULT の値が制約を満たさないと、追加は失敗します（同上）。
- 定数の DEFAULT で列を追加するときは、既存の行をすべて書き換える必要がないので、大きなテーブルでもすぐに終わります（同上）。

## 3. 列の削除と名前の変更

```sql
ALTER TABLE work_members DROP COLUMN phone;
ALTER TABLE work_members RENAME COLUMN prefecture TO pref;
ALTER TABLE work_members RENAME TO work_people;
```

- DROP COLUMN すると、その列のデータは消えます。その列を使っている表制約も一緒に削除されますが、ほかのテーブルの外部キーから参照されている列は、CASCADE を付けないと削除できません（公式ドキュメント「Modifying Tables」）。
- 列やテーブルの名前を変えると、その名前を使っている SQL（アプリのコードなど）は動かなくなります。

## 4. DEFAULT の変更

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN status text DEFAULT 'active';
ALTER TABLE work_members ALTER COLUMN status SET DEFAULT 'trial';
INSERT INTO work_members (id, name, prefecture) VALUES (21, '新規 会員', '東京都');
SELECT id, status FROM work_members WHERE id IN (1, 21) ORDER BY id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
ALTER TABLE
INSERT 0 1
 id | status 
----+--------
  1 | active
 21 | trial
(2 rows)

ROLLBACK
```

- DEFAULT を変えても、既存の行の値は変わりません。変わるのは、これから INSERT する行だけです（公式ドキュメント「Modifying Tables」）。
- `ALTER COLUMN 列 DROP DEFAULT` で DEFAULT を外すと、既定値は NULL になります（同上）。

## 5. 制約の追加と削除

制約は、表制約の書き方で追加します（公式ドキュメント「Modifying Tables」）。

```sql
ALTER TABLE work_members ADD CONSTRAINT 名前 UNIQUE (列);
ALTER TABLE work_members ADD CONSTRAINT 名前 CHECK (条件);
ALTER TABLE work_members ALTER COLUMN 列 SET NOT NULL;
```

- 制約は追加したときにすぐに検査されるので、**既存のデータが制約を満たしていないと、追加できません**（同上）。

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD CONSTRAINT work_members_name_key UNIQUE (name);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ERROR:  could not create unique index "work_members_name_key"
DETAIL:  Key (name)=(佐藤 健) is duplicated.
ROLLBACK
```

- 顧客には同姓同名の「佐藤 健」（id 3 と 15）がいるので、name に UNIQUE を追加できません。
- 制約を追加する前に、違反するデータがないかを SELECT で確かめます（`GROUP BY name HAVING count(*) > 1` など。2-2）。

制約を削除するには、制約の名前が必要です（公式ドキュメント「Modifying Tables」）。PostgreSQL が付けた名前は、information_schema で調べられます。

```sql
SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_name = 'order_items'
ORDER BY constraint_name;
```

実行結果:

```
         constraint_name         | constraint_type 
---------------------------------+-----------------
 order_items_line_no_not_null    | CHECK
 order_items_order_id_fkey       | FOREIGN KEY
 order_items_order_id_not_null   | CHECK
 order_items_pkey                | PRIMARY KEY
 order_items_product_id_fkey     | FOREIGN KEY
 order_items_product_id_not_null | CHECK
 order_items_quantity_check      | CHECK
 order_items_quantity_not_null   | CHECK
 order_items_unit_price_check    | CHECK
 order_items_unit_price_not_null | CHECK
(10 rows)
```

- 調べた名前を使って、`ALTER TABLE テーブル DROP CONSTRAINT 名前` で削除します。NOT NULL は `ALTER COLUMN 列 DROP NOT NULL` でも外せます（同上）。
- 上の一覧には、NOT NULL の制約（`_not_null` で終わる名前）も含まれています。information_schema では、その種類は CHECK と表示されます（上の実行結果）。

## 6. 既存データのあるテーブルに NOT NULL の列を追加する

既存の行がある状態で、DEFAULT のない NOT NULL の列を追加すると、既存の行の値が NULL になるので、失敗します。

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN member_rank text NOT NULL;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ERROR:  column "member_rank" of relation "work_members" contains null values
ROLLBACK
```

方法は 2 つあります。

1. **DEFAULT 付きで追加する**: `ADD COLUMN member_rank text NOT NULL DEFAULT 'standard'`。既存の行には DEFAULT の値が入ります。すべての行が同じ値でよい場合に向いています。
2. **NULL を許して追加 → UPDATE で値を入れる → SET NOT NULL**: 既存の行ごとに違う値を入れたい場合の手順です。公式ドキュメント「Modifying Tables」でも、既存の行にほとんど DEFAULT 以外の値を入れるなら、DEFAULT なしで列を追加し、UPDATE で値を入れてから DEFAULT を付けることが勧められています。

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN region text;
UPDATE work_members
SET region = CASE WHEN prefecture IN ('東京都', '神奈川県') THEN '関東'
                  WHEN prefecture IN ('大阪府', '京都府') THEN '関西'
                  ELSE 'その他' END;
ALTER TABLE work_members ALTER COLUMN region SET NOT NULL;
SELECT region, count(*) FROM work_members GROUP BY region ORDER BY region;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
UPDATE 20
ALTER TABLE
 region | count 
--------+-------
 その他 |     6
 関東   |     9
 関西   |     5
(3 rows)

ROLLBACK
```

- 3 つの文を 1 つのトランザクションにしているので、途中で失敗しても、中途半端な状態（列だけ追加されて値が NULL のまま）が残りません。

## 7. 型の変更

`ALTER COLUMN 列 TYPE 型` で型を変えられます。既存の値が暗黙の型変換で新しい型に変換できる場合だけ成功します。そうでなければ、`USING 式` で、古い値から新しい値を計算する方法を指定します（公式ドキュメント「Modifying Tables」）。

```sql
BEGIN;
CREATE TABLE work_events (id integer PRIMARY KEY, happened text);
INSERT INTO work_events VALUES (1, '2026-06-01'), (2, '2026-06-15');
ALTER TABLE work_events ALTER COLUMN happened TYPE date;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
ERROR:  column "happened" cannot be cast automatically to type date
HINT:  You might need to specify "USING happened::date".
ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_events (id integer PRIMARY KEY, happened text);
INSERT INTO work_events VALUES (1, '2026-06-01'), (2, '2026-06-15');
ALTER TABLE work_events ALTER COLUMN happened TYPE date USING happened::date;
SELECT id, happened, pg_typeof(happened) FROM work_events ORDER BY id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
ALTER TABLE
 id |  happened  | pg_typeof 
----+------------+-----------
  1 | 2026-06-01 | date
  2 | 2026-06-15 | date
(2 rows)

ROLLBACK
```

- text から date へは自動で変換されないので、USING で `happened::date` と変換の方法を指定します。エラーの HINT にも、USING を使うよう書かれています。
- 列に DEFAULT や制約があると、それらも新しい型に変換されますが、失敗したり思わぬ結果になったりすることがあります。型を変える前に制約を外し、後で付け直すのがよいとされています（公式ドキュメント「Modifying Tables」）。

## まとめ

- ADD COLUMN: 既存の行には DEFAULT の値（なければ NULL）が入る
- DROP COLUMN / RENAME COLUMN / RENAME TO: データや、名前を使っている SQL への影響に注意する
- SET DEFAULT: 既存の行は変わらない
- 制約の追加は、既存のデータをすぐに検査する。違反があれば追加できないので、事前に SELECT で確かめる。削除には制約の名前が必要
- NOT NULL の列の追加は、「DEFAULT 付きで追加」か「追加 → UPDATE → SET NOT NULL」
- 型の変更は、暗黙に変換できなければ USING で変換の方法を書く
- スキーマ変更も `BEGIN;` 〜 `ROLLBACK;` で試せる（4-1）

## 参照した公式ドキュメント

- Modifying Tables（列の追加・削除、制約の追加・削除、DEFAULT の変更、型の変更、名前の変更）
  https://www.postgresql.org/docs/18/ddl-alter.html
- ALTER TABLE
  https://www.postgresql.org/docs/18/sql-altertable.html
