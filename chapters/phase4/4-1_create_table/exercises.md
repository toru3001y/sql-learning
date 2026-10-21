# 4-1 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。自分で作るテーブルは `work_` で始め、問題を解き終えたら DROP TABLE で削除してください（README の「この Phase の進め方」）。解答（`answers.md`）は、DB に何も残らないように `BEGIN;` 〜 `ROLLBACK;` の中で実行しています。

## Q4-1-01 ★

id（integer）・name（text）・price（integer）の 3 列を持つテーブル work_products を作り、2 行を追加して、SELECT で確かめてください。最後に work_products を削除してください。

## Q4-1-02 ★

code（varchar(3)）の 1 列を持つテーブル work_codes を作り、'AB'・'ABC'・'ABCD' の 3 つを 1 行ずつ追加してください。どれがエラーになるかを確かめ、その理由を説明してください。

## Q4-1-03 ★

次の SQL を実行して、double precision と numeric の結果の違いを確かめてください。そのうえで、金額の列にどちらの型を使うべきかを答えてください。

```sql
SELECT 1.1::double precision * 3 AS 浮動小数点, 1.1::numeric * 3 AS numeric;
```

## Q4-1-04 ★

title（text）と status（text。省略したら 'todo'）の 2 列を持つテーブル work_tasks を作り、title だけを指定して 1 行を追加してください。status に何が入るかを確かめてください。

## Q4-1-05 ★

Q4-1-04 の work_tasks に、note（text。DEFAULT なし）の列もある形で作り直し、title だけを指定して 1 行を追加してください。note に何が入るかを確かめ、その理由を説明してください。

## Q4-1-06 ★

存在しないテーブル work_nothing に対して、`DROP TABLE work_nothing;` と `DROP TABLE IF EXISTS work_nothing;` を実行し、結果の違いを確かめてください。

## Q4-1-07 ★★

次の SQL を実行して、2 つの列の表示の違いを確かめ、その理由を説明してください。

```sql
SELECT timestamp '2026-03-01 09:00+00' AS timestamp型,
       timestamptz '2026-03-01 09:00+00' AS timestamptz型;
```

## Q4-1-08 ★★

0.1 を 10 回足した結果を、double precision と numeric で比べてください。10 行の表は VALUES（3-6）で作り、sum で合計します。

## Q4-1-09 ★★

次の 2 つの SQL を実行して結果を確かめ、1 つ目がエラーになる理由と、2 つ目がエラーにならない理由を説明してください。

```sql
SELECT 2147483647 + 1;
```

```sql
SELECT 2147483647::bigint + 1;
```

## Q4-1-10 ★★

amount（numeric(5, 2)）の 1 列を持つテーブル work_amounts を作り、123.456・123.454・1234.5 の 3 つを 1 行ずつ追加してください。どの値がどう保存されるか、どれがエラーになるかを確かめ、その理由を説明してください。

## Q4-1-11 ★★

次の情報を記録するテーブル work_payments を設計し、CREATE TABLE を書いてください。各列の型を選んだ理由も説明してください。

- 支払い id（増え続ける番号）
- 支払い日時（いつ支払われたかという時点）
- 金額（円未満の端数がある。小数第 2 位まで）
- 支払い方法（'cash' / 'card' / 'qr' のどれか。上限の長さに業務上の決まりはない）
- メモ（任意。長さの上限なし）

## Q4-1-12 ★★★

customers と同じ列・同じ型のテーブル work_customers を、sql/schema.sql を見ずに CREATE TABLE で書いてください（制約は NOT NULL だけでかまいません）。そのうえで、次の SQL で customers と work_customers の列の定義を並べて比べ、型や NOT NULL の違いがないかを確かめてください。

```sql
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name IN ('customers', 'work_customers')
ORDER BY column_name, table_name;
```

## Q4-1-13 ★★★

次の 4 つの文を順に 1 文ずつ実行し、ROLLBACK の後に work_temp がどうなっているかを確かめてください。そのうえで、CREATE TABLE を ROLLBACK で取り消せることが、学習で何に役立つかを考えてください。

```sql
BEGIN;
CREATE TABLE work_temp (x integer);
ROLLBACK;
SELECT * FROM work_temp;
```
