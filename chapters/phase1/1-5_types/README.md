# 1-5 データ型の基本と型変換（CAST）

## 学習目標

- [サンプルのテーブル](../../sample-tables.md)で使っている主な型を説明できる
- `pg_typeof` で、値や式の型を確かめられる
- CAST と `::` で型を変換できる。変換できない値でエラーになることを説明できる
- 整数どうしの割り算が切り捨てになることを理解し、意図した結果を出せる
- date・timestamp・timestamptz の違いを説明できる

## 1. サンプルのテーブルで使っている型

| 型 | 内容 | 使っている列の例 |
|---|---|---|
| `bigint` | 8 バイトの整数 | 各テーブルの id |
| `integer` | 4 バイトの整数（-2147483648〜+2147483647） | price, stock, quantity, unit_price |
| `numeric` | 桁数を指定できる**正確な**数値 | （列にはない。`1.1` のような小数の定数や、計算の結果に現れる） |
| `text` | 長さの制限のない文字列 | name, email, status |
| `date` | 日付（時刻なし） | birth_date, released_on |
| `timestamptz` | タイムゾーン付きの日時 | registered_at, ordered_at, shipped_at |
| `boolean` | 真偽値（true / false） | （列にはない。比較の結果に現れる） |

- numeric について、公式ドキュメントは "especially recommended for storing monetary amounts and other quantities where exactness is required" と書いています。
- 一方、`real` と `double precision`（浮動小数点数）は "inexact"（不正確）で、値によっては近似値として保存されます。
- 金額には、浮動小数点数ではなく numeric か整数を使います（型の選び方は 4-1 で扱います）。
- `timestamptz` は `timestamp with time zone` の省略形です。公式ドキュメントでは、この省略形は PostgreSQL 拡張だとされています。
- `text` は標準 SQL にはない型ですが、公式ドキュメントでは PostgreSQL の "native string data type" と説明されています（text と varchar の使い分けは 4-1 で扱います）。

## 2. pg_typeof で型を確かめる

`pg_typeof(値)` は、渡した値の型の名前を返します（PostgreSQL の関数）。

```sql
SELECT pg_typeof(42) AS 整数の定数, pg_typeof(4.2) AS 小数の定数, pg_typeof(true) AS 真偽値, pg_typeof(now()) AS 現在時刻;
```

実行結果:

```
 整数の定数 | 小数の定数 | 真偽値  |         現在時刻         
------------+------------+---------+--------------------------
 integer    | numeric    | boolean | timestamp with time zone
(1 row)
```

- 小数点のない数値の定数は integer、小数点のある定数は numeric です（1-1）。
- `now()` は現在の日時を返す関数で、型は timestamp with time zone です。

## 3. CAST と `::`

型を変換するには、次の 2 つの書き方があります。どちらも同じ意味です。

| 書き方 | 位置付け |
|---|---|
| `CAST(値 AS 型)` | 標準 SQL の書き方 |
| `値::型` | PostgreSQL で昔から使われてきた書き方（公式ドキュメントでは "historical PostgreSQL usage"） |

```sql
SELECT CAST('2025-10-01' AS date) AS cast_の書き方, '2025-10-01'::date AS コロン2つの書き方, 42::text AS 数値を文字列に;
```

実行結果:

```
 cast_の書き方 | コロン2つの書き方 | 数値を文字列に 
---------------+-------------------+----------------
 2025-10-01    | 2025-10-01        | 42
(1 row)
```

この教材では、短く書ける `::` を主に使います。ほかのデータベースでも動く SQL にしたいときは、CAST を使ってください。

### 変換できない値はエラーになる

変換先の型として解釈できない文字列を渡すと、エラーになります。

```sql
SELECT 'abc'::integer;
```

実行結果:

```
ERROR:  invalid input syntax for type integer: "abc"
LINE 1: SELECT 'abc'::integer;
               ^
```

## 4. 整数どうしの割り算

**integer どうしの割り算は、結果も整数になり、小数部分は 0 の方向へ切り捨てられます**（公式ドキュメント: "for integral types, division truncates the result towards zero"）。

```sql
SELECT 10 / 4 AS 整数どうし, 10.0 / 4 AS 片方が小数, 10 / 4.0 AS もう片方が小数, (-10) / 4 AS 負の数, 10 % 4 AS 余り;
```

実行結果:

```
 整数どうし |     片方が小数     |   もう片方が小数   | 負の数 | 余り 
------------+--------------------+--------------------+--------+------
          2 | 2.5000000000000000 | 2.5000000000000000 |     -2 |    2
(1 row)
```

- `10 / 4` は 2.5 ではなく 2 です。`(-10) / 4` も -2.5 ではなく -2 になります（0 の方向へ切り捨て）。
- どちらかを numeric にすると、小数まで計算されます。列どうしの割り算では、`列::numeric / 列` のように片方を変換します（演習 Q1-5-04）。
- `%` は割り算の余りです。

## 5. 暗黙の型変換

型が違う値どうしを比べたり計算したりするとき、PostgreSQL が自動で型を合わせることがあります。

### 文字列の定数は、相手の型に合わせて解釈される

- シングルクォートで囲んだ文字列の定数は、型を指定しなければ、最初は **unknown** という仮の型になります。
- 比較の相手が integer なら、その文字列は integer として解釈されます。

```sql
SELECT pg_typeof('2025-10-01') AS 定数だけの型, pg_typeof('2025-10-01'::date) AS 変換後の型;
```

実行結果:

```
 定数だけの型 | 変換後の型 
--------------+------------
 unknown      | date
(1 row)
```

これまで `WHERE birth_date < '1980-01-01'` や `WHERE ordered_at >= '2025-10-01'` と書けたのは、この仕組みのおかげです。文字列の定数が、列の型（date や timestamptz）として解釈されていました。

### 数値と文字列の連結

`||` は、片方が文字列でなければ、文字列に変換してから連結します（1-1）。

```sql
SELECT 'id: ' || 42 AS 連結;
```

実行結果:

```
  連結  
--------
 id: 42
(1 row)
```

## 6. date・timestamp・timestamptz

| 型 | 内容 |
|---|---|
| `date` | 日付だけ。時刻を持たない |
| `timestamp`（timestamp without time zone） | 日付と時刻。タイムゾーンを持たない |
| `timestamptz`（timestamp with time zone） | 日付と時刻。内部では UTC で保存し、表示するときにセッションのタイムゾーンに変換する |

**timestamp** について、公式ドキュメントは次のように説明しています。

> In a value that has been determined to be `timestamp without time zone`, PostgreSQL will silently ignore any time zone indication.

`+00` のようなタイムゾーンを書いても、timestamp に変換すると、エラーにもならずに無視されます（演習 Q1-5-11）。

**timestamptz** では、タイムゾーンを書かない入力は、セッションのタイムゾーン（Asia/Tokyo）の時刻として解釈されます（1-2）。

timestamptz を date に変換すると、セッションのタイムゾーンで見た日付になります。

```sql
SELECT '2025-09-30 15:15:00+00'::timestamptz AS 日時, '2025-09-30 15:15:00+00'::timestamptz::date AS 日付;
```

実行結果:

```
          日時          |    日付    
------------------------+------------
 2025-10-01 00:15:00+09 | 2025-10-01
(1 row)
```

- UTC の 9 月 30 日 15:15 は、日本時間では 10 月 1 日 0:15 です。
- セッションのタイムゾーンが Asia/Tokyo なので、date に変換すると 10 月 1 日になります。
- 日時の関数とタイムゾーンは、1-6 で扱います。

## まとめ

- 型は `pg_typeof` で確かめられる
- 型の変換は `CAST(値 AS 型)`（標準 SQL）か `値::型`（PostgreSQL で昔から使われている書き方）。解釈できない値はエラー
- integer どうしの割り算は、0 の方向へ切り捨て。小数まで出したいときは、片方を numeric にする
- 文字列の定数は、最初は unknown 型で、比較の相手などの型に合わせて解釈される
- timestamp はタイムゾーンを持たず、入力のタイムゾーンを無視する。timestamptz はタイムゾーンを考慮する
- 金額には、浮動小数点数ではなく numeric か整数を使う

## 参照した公式ドキュメント

- Numeric Types（整数型の範囲、numeric は正確で金額向き、浮動小数点数は不正確、numeric の丸め）
  https://www.postgresql.org/docs/18/datatype-numeric.html
- Date/Time Types（型の一覧、timestamptz は PostgreSQL 拡張の省略形、timestamp はタイムゾーンを無視する）
  https://www.postgresql.org/docs/18/datatype-datetime.html
- Character Types（text は長さの制限がなく、標準 SQL にはない型）
  https://www.postgresql.org/docs/18/datatype-character.html
- Value Expressions: Type Casts（CAST と `::`）
  https://www.postgresql.org/docs/18/sql-expressions.html
- Mathematical Functions and Operators（割り算: 整数型は 0 の方向へ切り捨て）
  https://www.postgresql.org/docs/18/functions-math.html
- Type Conversion: Overview（文字列の定数は最初 unknown 型）
  https://www.postgresql.org/docs/18/typeconv-overview.html
- Type Conversion: Operators（unknown 型の引数は、もう一方の引数と同じ型とみなす）
  https://www.postgresql.org/docs/18/typeconv-oper.html
- System Information Functions（pg_typeof）
  https://www.postgresql.org/docs/18/functions-info.html
