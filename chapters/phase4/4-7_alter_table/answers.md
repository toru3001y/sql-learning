# 4-7 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

解答は、`BEGIN;` から練習用のテーブルの作成、`ROLLBACK;` までをまとめて psql で実行したものです。

## Q4-7-01 ★

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN phone text;
SELECT * FROM work_members WHERE id <= 3 ORDER BY id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
 id |   name    | prefecture | phone  
----+-----------+------------+--------
  1 | 山田 太郎 | 東京都     | (null)
  2 | 鈴木 花子 | 東京都     | (null)
  3 | 佐藤 健   | 大阪府     | (null)
(3 rows)

ROLLBACK
```

- DEFAULT を指定していないので、既存の行の phone は NULL です（公式ドキュメント「Modifying Tables」）。

## Q4-7-02 ★

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN status text DEFAULT 'active';
SELECT status, count(*) FROM work_members GROUP BY status;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
 status | count 
--------+-------
 active |    20
(1 row)

ROLLBACK
```

- DEFAULT 付きで列を追加すると、既存の 20 行すべてに DEFAULT の値が入ります（公式ドキュメント「Modifying Tables」）。

## Q4-7-03 ★

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members RENAME COLUMN prefecture TO pref;
SELECT prefecture FROM work_members;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
ERROR:  column "prefecture" does not exist
LINE 1: SELECT prefecture FROM work_members;
               ^
ROLLBACK
```

- 列の名前を変えると、古い名前（prefecture）は使えなくなります。その名前を使っている SQL は、すべて直す必要があります。

## Q4-7-04 ★

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN phone text;
ALTER TABLE work_members DROP COLUMN phone;
SELECT column_name FROM information_schema.columns
WHERE table_name = 'work_members' ORDER BY ordinal_position;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
ALTER TABLE
 column_name 
-------------
 id
 name
 prefecture
(3 rows)

ROLLBACK
```

- DROP COLUMN で、列とそのデータが削除されます（公式ドキュメント「Modifying Tables」）。

## Q4-7-05 ★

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

- 会員 1 は 'active' のまま、会員 21 は 'trial' です。DEFAULT の変更は、既存の行には影響せず、これからの INSERT にだけ効きます（公式ドキュメント「Modifying Tables」）。

## Q4-7-06 ★★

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

- DEFAULT がないので、既存の 20 行の member_rank は NULL になろうとし、NOT NULL に違反します。

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN member_rank text NOT NULL DEFAULT 'standard';
SELECT member_rank, count(*) FROM work_members GROUP BY member_rank;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
 member_rank | count 
-------------+-------
 standard    |    20
(1 row)

ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN member_rank text;
UPDATE work_members SET member_rank = CASE WHEN prefecture = '東京都' THEN 'gold' ELSE 'standard' END;
ALTER TABLE work_members ALTER COLUMN member_rank SET NOT NULL;
SELECT member_rank, count(*) FROM work_members GROUP BY member_rank ORDER BY member_rank;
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
 member_rank | count 
-------------+-------
 gold        |     6
 standard    |    14
(2 rows)

ROLLBACK
```

- 1 は、DEFAULT 付きで追加するので、既存の行に DEFAULT の値が入り、NOT NULL を満たします。
- 2 は、行ごとに値が違うので、「NULL を許して追加 → UPDATE → SET NOT NULL」の順にします（README の 6 節）。
- 2 で `DEFAULT 'standard'` を付けて追加してから、東京都だけ UPDATE する方法もあります。

## Q4-7-07 ★★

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

```sql
SELECT name, count(*)
FROM customers
GROUP BY name
HAVING count(*) > 1;
```

実行結果:

```
  name   | count 
---------+-------
 佐藤 健 |     2
(1 row)
```

- 「佐藤 健」が 2 人いるので、name に UNIQUE を追加できません。制約は追加したときにすぐに検査されます（公式ドキュメント「Modifying Tables」）。
- work_members は customers から作ったので、customers で調べても同じ結果です。
- 同姓同名はありうるので、そもそも name に UNIQUE を付けるのは設計として誤りです。制約を追加できないことが、設計の誤りに気付くきっかけになります。

## Q4-7-08 ★★

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD CONSTRAINT prefecture_not_empty CHECK (prefecture <> '');
INSERT INTO work_members (id, name, prefecture) VALUES (21, '新規 会員', '');
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
ERROR:  new row for relation "work_members" violates check constraint "prefecture_not_empty"
DETAIL:  Failing row contains (21, 新規 会員, ).
ROLLBACK
```

- 既存のデータに空文字列の都道府県はないので、制約は追加できます。その後の空文字列の INSERT は、制約の違反でエラーになります。

## Q4-7-09 ★★

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD CONSTRAINT id_max CHECK (id <= 100);
ALTER TABLE work_members ADD CONSTRAINT id_max_10 CHECK (id <= 10);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
ERROR:  check constraint "id_max_10" of relation "work_members" is violated by some row
ROLLBACK
```

- id_max は、既存の id（1〜20）がすべて 100 以下なので追加できます。
- id_max_10 は、id 11〜20 の行が違反するので追加できません。エラーのメッセージは「一部の行が違反している」と表示しています。

## Q4-7-10 ★★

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

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
SELECT constraint_name FROM information_schema.table_constraints
WHERE table_name = 'work_members' AND constraint_type = 'PRIMARY KEY';
ALTER TABLE work_members DROP CONSTRAINT work_members_pkey;
SELECT constraint_name FROM information_schema.table_constraints
WHERE table_name = 'work_members' AND constraint_type = 'PRIMARY KEY';
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
  constraint_name  
-------------------
 work_members_pkey
(1 row)

ALTER TABLE
 constraint_name 
-----------------
(0 rows)

ROLLBACK
```

- 制約を削除するには名前が必要です。名前を付けていない制約は、PostgreSQL が付けた名前を調べて使います（公式ドキュメント「Modifying Tables」）。
- 公式ドキュメントでは psql の `\d テーブル名` で調べる方法が紹介されていますが、A5M2 からは information_schema.table_constraints で調べられます。
- 主キーの制約は、ほかのテーブルの外部キーから参照されていると、CASCADE を付けないと削除できません（同上）。

## Q4-7-11 ★★

```sql
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members RENAME TO work_people;
SELECT count(*) FROM work_people;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 20
ALTER TABLE
 count 
-------
    20
(1 row)

ROLLBACK
```

- テーブル名を変えても、データはそのままです。
- 解き終えたら、`DROP TABLE work_people;` で削除します（名前を変えたので、work_members では削除できません）。

## Q4-7-12 ★★★

```sql
BEGIN;
CREATE TABLE work_events (id integer PRIMARY KEY, happened text);
INSERT INTO work_events VALUES (1, '2026-06-01'), (2, '2026-06-15'), (3, '不明');
ALTER TABLE work_events ALTER COLUMN happened TYPE date
USING CASE WHEN happened = '不明' THEN NULL ELSE happened::date END;
SELECT id, happened FROM work_events ORDER BY id;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 3
ALTER TABLE
 id |  happened  
----+------------
  1 | 2026-06-01
  2 | 2026-06-15
  3 | (null)
(3 rows)

ROLLBACK
```

- USING には、古い値から新しい値を計算する式を書きます（公式ドキュメント「Modifying Tables」）。CASE で '不明' を NULL にし、それ以外を date に変換しています。
- `USING happened::date` だけだと、'不明' を date に変換できないのでエラーになり、型の変更全体が失敗します。

```sql
BEGIN;
CREATE TABLE work_events (id integer PRIMARY KEY, happened text);
INSERT INTO work_events VALUES (1, '2026-06-01'), (2, '2026-06-15'), (3, '不明');
ALTER TABLE work_events ALTER COLUMN happened TYPE date USING happened::date;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 3
ERROR:  invalid input syntax for type date: "不明"
ROLLBACK
```

## Q4-7-13 ★★★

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

- 列の追加・値の設定・NOT NULL の設定を 1 つのトランザクションにしているので、途中で失敗しても、中途半端な状態が残りません（README の 6 節）。
- 自分で試すときは、`ROLLBACK;` の代わりに `COMMIT;` を実行すると、変更が確定します。確定した後は、`DROP TABLE work_members;` で削除してください。
- 実際のアプリでは、このような「スキーマの変更とデータの移行」を、マイグレーションとして管理します（Phase 10 の Flyway）。
