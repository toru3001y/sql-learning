# 4-1 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

DB に何も残らないように、解答は `BEGIN;` 〜 `ROLLBACK;` の中で実行しています。自分で試すときは、`BEGIN;` と `ROLLBACK;` を省いて実行し、最後に `DROP TABLE` で削除してもかまいません。

## Q4-1-01 ★

```sql
BEGIN;
CREATE TABLE work_products (
    id    integer,
    name  text,
    price integer
);
INSERT INTO work_products (id, name, price) VALUES (1, 'ボールペン', 120), (2, 'ノート', 180);
SELECT * FROM work_products;
DROP TABLE work_products;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
 id |    name    | price 
----+------------+-------
  1 | ボールペン |   120
  2 | ノート     |   180
(2 rows)

DROP TABLE
ROLLBACK
```

- `DROP TABLE work_products;` で、テーブルとデータを削除します。
- `INSERT 0 2` は、2 行を追加したという psql の表示です（INSERT は 4-4 で扱います）。

## Q4-1-02 ★

```sql
BEGIN;
CREATE TABLE work_codes (code varchar(3));
INSERT INTO work_codes VALUES ('AB');
INSERT INTO work_codes VALUES ('ABC');
SELECT code, length(code) FROM work_codes;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
INSERT 0 1
 code | length 
------+--------
 AB   |      2
 ABC  |      3
(2 rows)

ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_codes (code varchar(3));
INSERT INTO work_codes VALUES ('ABCD');
SELECT 1;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  value too long for type character varying(3)
ERROR:  current transaction is aborted, commands ignored until end of transaction block
ROLLBACK
```

- varchar(3) は 3 文字までです。'ABCD' は 4 文字なのでエラーになります（公式ドキュメント「Character Types」）。
- 自動で 'ABC' に切り詰められることはありません。
- エラーが起きると、そのトランザクションの中では、ROLLBACK するまでほかの文を実行できなくなります。上の `SELECT 1;` も「current transaction is aborted」というエラーになっています（Phase 6 で扱います）。解答を 2 つに分けているのはそのためです。

## Q4-1-03 ★

```sql
SELECT 1.1::double precision * 3 AS 浮動小数点, 1.1::numeric * 3 AS numeric;
```

実行結果:

```
     浮動小数点     | numeric 
--------------------+---------
 3.3000000000000003 |     3.3
(1 row)
```

- double precision では、3.3000000000000003 になります。1.1 は 2 進数で正確に表せず、近い値として保存されるためです。
- 金額には numeric（円単位で端数がなければ integer）を使います。公式ドキュメント「Numeric Types」でも、金額のように正確な保存と計算が必要なら numeric を使うよう書かれています。

## Q4-1-04 ★

```sql
BEGIN;
CREATE TABLE work_tasks (
    title  text,
    status text DEFAULT 'todo'
);
INSERT INTO work_tasks (title) VALUES ('教材を読む');
SELECT * FROM work_tasks;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
   title    | status 
------------+--------
 教材を読む | todo
(1 row)

ROLLBACK
```

## Q4-1-05 ★

```sql
BEGIN;
CREATE TABLE work_tasks (
    title  text,
    status text DEFAULT 'todo',
    note   text
);
INSERT INTO work_tasks (title) VALUES ('教材を読む');
SELECT * FROM work_tasks;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
   title    | status |  note  
------------+--------+--------
 教材を読む | todo   | (null)
(1 row)

ROLLBACK
```

- note には DEFAULT がないので、省略すると NULL が入ります。DEFAULT を明示していない列の既定値は NULL です（公式ドキュメント「Default Values」）。
- 「作り直す」ときは、`DROP TABLE work_tasks;` で消してから CREATE TABLE します。同じ名前のテーブルがあると、CREATE TABLE はエラーになります。

## Q4-1-06 ★

```sql
DROP TABLE work_nothing;
```

実行結果:

```
ERROR:  table "work_nothing" does not exist
```

```sql
DROP TABLE IF EXISTS work_nothing;
```

実行結果:

```
NOTICE:  table "work_nothing" does not exist, skipping
DROP TABLE
```

- IF EXISTS を付けると、テーブルがなくてもエラーにならず、NOTICE（お知らせ）だけが出ます。
- 何度実行しても同じ結果になる SQL（作り直し用のスクリプトなど）で使います。sql/reset.sql も `DROP TABLE IF EXISTS` を使っています。

## Q4-1-07 ★★

```sql
SELECT timestamp '2026-03-01 09:00+00' AS timestamp型,
       timestamptz '2026-03-01 09:00+00' AS timestamptz型;
```

実行結果:

```
     timestamp型     |     timestamptz型      
---------------------+------------------------
 2026-03-01 09:00:00 | 2026-03-01 18:00:00+09
(1 row)
```

- timestamp は、入力のタイムゾーン（+00）を無視するので、09:00 のままです（公式ドキュメント「Date/Time Types」）。
- timestamptz は、「UTC の 9 時」として UTC で保存し、表示するときにセッションのタイムゾーン（Asia/Tokyo）に変換するので、18:00+09 と表示されます（同上）。
- 同じ文字列から、別の時点を表す値ができています。時点を記録する列には timestamptz を使います。

## Q4-1-08 ★★

```sql
SELECT sum(x::double precision) AS 浮動小数点, sum(x::numeric) AS numeric
FROM (VALUES (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1)) AS t (x);
```

実行結果:

```
     浮動小数点     | numeric 
--------------------+---------
 0.9999999999999999 |     1.0
(1 row)
```

- double precision の合計は、1 にわずかに届きません。1 回ごとの小さな誤差が積み重なっています。
- 金額を浮動小数点型で持つと、合計や比較（`= 1`）が期待どおりにならないことがあります。公式ドキュメント「Numeric Types」にも、浮動小数点の値の等しさの比較は期待どおりに動かないことがあると書かれています。

## Q4-1-09 ★★

```sql
SELECT 2147483647 + 1;
```

実行結果:

```
ERROR:  integer out of range
```

```sql
SELECT 2147483647::bigint + 1;
```

実行結果:

```
  ?column?  
------------
 2147483648
(1 row)
```

- `2147483647` は integer の最大値で、`+ 1` は integer どうしの計算です。結果が integer の範囲を超えるのでエラーになります（公式ドキュメント「Numeric Types」）。
- 一方を bigint にすると、bigint の計算になり、範囲に収まります。
- 件数が増え続ける id などは、integer の上限（約 21 億）に届かないかを考えて型を選びます。この教材の id が bigint なのは、そのためです。

## Q4-1-10 ★★

```sql
BEGIN;
CREATE TABLE work_amounts (amount numeric(5, 2));
INSERT INTO work_amounts VALUES (123.456), (123.454);
SELECT amount FROM work_amounts;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 2
 amount 
--------
 123.46
 123.45
(2 rows)

ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_amounts (amount numeric(5, 2));
INSERT INTO work_amounts VALUES (1234.5);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  numeric field overflow
DETAIL:  A field with precision 5, scale 2 must round to an absolute value less than 10^3.
ROLLBACK
```

- numeric(5, 2) は「全体で 5 桁、そのうち小数点以下 2 桁」なので、整数部は 3 桁までです。
- 小数点以下が 2 桁より多い値は、2 桁に丸められます（123.456 → 123.46、123.454 → 123.45）。そのうえで、整数部が 3 桁を超えるとエラーになります（公式ドキュメント「Numeric Types」）。
- 1234.5 は整数部が 4 桁なので、エラーです。

## Q4-1-11 ★★

```sql
BEGIN;
CREATE TABLE work_payments (
    id      bigint,
    paid_at timestamptz,
    amount  numeric(12, 2),
    method  text,
    memo    text
);
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = 'work_payments'
ORDER BY ordinal_position;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
 column_name |        data_type         
-------------+--------------------------
 id          | bigint
 paid_at     | timestamp with time zone
 amount      | numeric
 method      | text
 memo        | text
(5 rows)

ROLLBACK
```

- id: 増え続ける番号なので bigint。自動採番（IDENTITY）は 4-3 で加えます。
- paid_at: 支払われた時点なので timestamptz。
- amount: 端数があり、正確さが必要なので numeric。桁数（12, 2）は、扱う金額の上限から決めます。
- method: 長さの上限に業務上の決まりがないので text。「3 つのどれか」は、CHECK 制約（4-2）で表します。
- memo: 任意で上限なしなので text（NOT NULL を付けない）。
- information_schema.columns は、テーブルの列の定義を問い合わせられるビューです。A5M2 でも、この SQL で列の型を確かめられます。

## Q4-1-12 ★★★

```sql
BEGIN;
CREATE TABLE work_customers (
    id            bigint      NOT NULL,
    name          text        NOT NULL,
    email         text        NOT NULL,
    prefecture    text        NOT NULL,
    birth_date    date,
    registered_at timestamptz NOT NULL,
    referrer_id   bigint
);
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name IN ('customers', 'work_customers')
ORDER BY column_name, table_name;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
   table_name   |  column_name  |        data_type         | is_nullable 
----------------+---------------+--------------------------+-------------
 customers      | birth_date    | date                     | YES
 work_customers | birth_date    | date                     | YES
 customers      | email         | text                     | NO
 work_customers | email         | text                     | NO
 customers      | id            | bigint                   | NO
 work_customers | id            | bigint                   | NO
 customers      | name          | text                     | NO
 work_customers | name          | text                     | NO
 customers      | prefecture    | text                     | NO
 work_customers | prefecture    | text                     | NO
 customers      | referrer_id   | bigint                   | YES
 work_customers | referrer_id   | bigint                   | YES
 customers      | registered_at | timestamp with time zone | NO
 work_customers | registered_at | timestamp with time zone | NO
(14 rows)

ROLLBACK
```

- 列ごとに、customers と work_customers の行が並びます。data_type と is_nullable が同じなら、型と NOT NULL は一致しています。
- 配布版の customers には、ほかに次の定義があります（sql/schema.sql）。4-2 と 4-3 で扱います。
  - id: `GENERATED ALWAYS AS IDENTITY PRIMARY KEY`（自動採番と主キー）
  - email: `UNIQUE`（一意制約）
  - referrer_id: `REFERENCES customers (id)`（外部キー）
- information_schema.columns の data_type では、timestamptz は `timestamp with time zone` と表示されます。

## Q4-1-13 ★★★

```sql
BEGIN;
CREATE TABLE work_temp (x integer);
ROLLBACK;
SELECT * FROM work_temp;
```

実行結果:

```
BEGIN
CREATE TABLE
ROLLBACK
ERROR:  relation "work_temp" does not exist
LINE 1: SELECT * FROM work_temp;
                      ^
```

- ROLLBACK で、CREATE TABLE も取り消されています。最後の SELECT は「work_temp は存在しない」というエラーになります。
- PostgreSQL では、CREATE TABLE や DROP TABLE などの DDL も、トランザクションの中で実行して ROLLBACK で取り消せます（上の実行結果を根拠にしています。【未確認】: 公式ドキュメントで、DDL 全般がトランザクションで取り消せることを明記した箇所は確認していません）。
- テーブルの定義を試すときも、`BEGIN;` 〜 `ROLLBACK;` の中で行えば、失敗しても何も残りません。4-7（ALTER TABLE）の演習で役立ちます。
