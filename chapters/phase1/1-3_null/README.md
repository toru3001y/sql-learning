# 1-3 NULL と三値論理、IS NULL、COALESCE

## 学習目標

- NULL が「値がない・不明」を表すことを説明できる
- `= NULL` では NULL の行を取り出せない理由を、三値論理で説明できる
- IS NULL / IS NOT NULL で、NULL かどうかを判定できる
- COALESCE と NULLIF で、NULL と普通の値を置き換えられる
- IS DISTINCT FROM で、NULL を含めて「等しくない」を判定できる
- NULL と空文字列の違いを説明できる

## 1. NULL とは

NULL は「値がない」「値が分からない」ことを表す特別な値です。[サンプルのテーブル](../../sample-tables.md)では、次の列に NULL が入っています。

| 列 | NULL の意味 |
|---|---|
| customers.birth_date | 誕生日が未登録 |
| customers.referrer_id | 紹介者がいない |
| products.discontinued_at | 販売中（まだ販売終了していない） |
| orders.shipped_at | まだ出荷していない |
| categories.parent_id | 最上位のカテゴリ |

NULL は 0 や空文字列 `''` とは違います。0 や `''` は「値がある」状態で、NULL は「値がない」状態です（9 節）。

## 2. `= NULL` では NULL の行を取り出せない

未出荷の注文（shipped_at が NULL）を、次のように取り出そうとしても、1 件も返りません。

```sql
SELECT id, status, shipped_at FROM orders WHERE shipped_at = NULL;
```

実行結果:

```
 id | status | shipped_at 
----+--------+------------
(0 rows)
```

公式ドキュメントでは、比較演算子について次のように説明しています。

> Ordinary comparison operators yield null (signifying "unknown"), not true or false, when either input is null. For example, `7 = NULL` yields null, as does `7 <> NULL`.

> Do *not* write `expression = NULL` because `NULL` is not "equal to" `NULL`. (The null value represents an unknown value, and it is not known whether two unknown values are equal.)

`shipped_at = NULL` は、どの行でも true にはならず、NULL（不明）になります。WHERE は条件が true の行だけを残すので（1-2）、1 件も残りません。

```sql
SELECT NULL = NULL AS "NULL = NULL", 7 = NULL AS "7 = NULL", 7 <> NULL AS "7 <> NULL";
```

実行結果:

```
 NULL = NULL | 7 = NULL | 7 <> NULL 
-------------+----------+-----------
 (null)      | (null)   | (null)
(1 row)
```

## 3. 三値論理

SQL の条件は、true・false の 2 つではなく、**true・false・NULL（不明）の 3 つの値**をとります。これを三値論理と呼びます。AND・OR・NOT の結果は、公式ドキュメントの真理値表のとおりです。

| a | b | a AND b | a OR b |
|---|---|---|---|
| TRUE | TRUE | TRUE | TRUE |
| TRUE | FALSE | FALSE | TRUE |
| TRUE | NULL | NULL | TRUE |
| FALSE | FALSE | FALSE | FALSE |
| FALSE | NULL | FALSE | NULL |
| NULL | NULL | NULL | NULL |

| a | NOT a |
|---|---|
| TRUE | FALSE |
| FALSE | TRUE |
| NULL | NULL |

見分けるときのコツは、「NULL を true と false のどちらに置き換えても結果が同じなら、その結果になる。変わるなら NULL」と考えることです。

- `TRUE OR NULL`: NULL が true でも false でも結果は true なので、TRUE。
- `FALSE AND NULL`: NULL が true でも false でも結果は false なので、FALSE。
- `TRUE AND NULL`: NULL が true なら true、false なら false になるので、NULL。

**NOT を付けても NULL は NULL のまま**です。そのため、`WHERE NOT (shipped_at = NULL)` と書いても、やはり 1 件も返りません。

```sql
SELECT id, status, shipped_at FROM orders WHERE NOT (shipped_at = NULL);
```

実行結果:

```
 id | status | shipped_at 
----+--------+------------
(0 rows)
```

## 4. IS NULL / IS NOT NULL

NULL かどうかを調べるには、`IS NULL` / `IS NOT NULL` を使います。比較演算子と違い、値が NULL でも NULL にはならず、true か false を返します。

```sql
SELECT NULL IS NULL AS "NULL IS NULL", 7 IS NULL AS "7 IS NULL", NULL IS NOT NULL AS "NULL IS NOT NULL";
```

実行結果:

```
 NULL IS NULL | 7 IS NULL | NULL IS NOT NULL 
--------------+-----------+------------------
 t            | f         | f
(1 row)
```

未出荷の注文は、次のように取り出せます。

```sql
SELECT id, status, shipped_at FROM orders WHERE shipped_at IS NULL;
```

実行結果:

```
 id |  status   | shipped_at 
----+-----------+------------
  6 | cancelled | (null)
 14 | cancelled | (null)
 20 | cancelled | (null)
 31 | cancelled | (null)
 32 | cancelled | (null)
 34 | cancelled | (null)
 45 | cancelled | (null)
 54 | pending   | (null)
 55 | pending   | (null)
 56 | pending   | (null)
 57 | pending   | (null)
 58 | pending   | (null)
 59 | pending   | (null)
 60 | pending   | (null)
(14 rows)
```

pending（未出荷）と cancelled（キャンセル）の注文が、shipped_at が NULL の行です。

## 5. 計算や連結に NULL が入ると

算術演算や `||` による連結では、どちらかが NULL なら、結果も NULL になります。

```sql
SELECT 1 + NULL AS 加算, 'a' || NULL AS 連結;
```

実行結果:

```
  加算  |  連結  
--------+--------
 (null) | (null)
(1 row)
```

たとえば「名前 || ' ' || 紹介者の名前」のような連結では、どれか 1 つが NULL だと、全体が NULL になります。NULL を無視して連結したいときは、1-6 で扱う `concat` 関数を使います。

## 6. COALESCE

`COALESCE(値1, 値2, ...)` は、引数のうち **NULL でない最初の値**を返します。すべてが NULL のときだけ NULL を返します。NULL を既定の値に置き換えるときによく使います。

```sql
SELECT id, name, parent_id, COALESCE(parent_id, 0) AS 親id_0なら最上位 FROM categories;
```

実行結果:

```
 id |    name    | parent_id | 親id_0なら最上位 
----+------------+-----------+------------------
  1 | 家電       |    (null) |                0
  2 | PC周辺機器 |         1 |                1
  3 | キーボード |         2 |                2
  4 | マウス     |         2 |                2
  5 | ケーブル   |         2 |                2
  6 | 書籍       |    (null) |                0
  7 | 技術書     |         6 |                6
  8 | 食品       |    (null) |                0
  9 | 飲料       |         8 |                8
 10 | 菓子       |         8 |                8
(10 rows)
```

- 引数は、すべて**共通の型に変換できる**必要があります。結果もその型になります。
  - date 型の列と文字列 `'未登録'` を混ぜると、`'未登録'` を date に変換できずにエラーになります（演習 Q1-3-09）。
- 公式ドキュメントでは、COALESCE は標準 SQL の関数で、ほかのデータベースの `NVL` や `IFNULL` に似た機能だと説明されています。

## 7. NULLIF

`NULLIF(値1, 値2)` は、値1 と値2 が等しければ NULL を、そうでなければ値1 を返します。COALESCE の逆向きの働きをします。

```sql
SELECT id, name, stock, NULLIF(stock, 0) AS 在庫_0はnull FROM products WHERE id IN (1, 2, 3, 11, 15);
```

実行結果:

```
 id |           name            | stock | 在庫_0はnull 
----+---------------------------+-------+--------------
  1 | メカニカルキーボード K1   |    12 |           12
  2 | 静音キーボード S2         |    30 |           30
  3 | テンキーレスキーボード T3 |     0 |       (null)
 11 | HDMI ケーブル 2m          |     0 |       (null)
 15 | Web カメラ HD             |     0 |       (null)
(5 rows)
```

よく使うのは、**ゼロ除算を避ける**場面です。0 で割るとエラーになりますが、NULLIF で 0 を NULL に変えておけば、結果が NULL になるだけでエラーにはなりません（演習 Q1-3-08）。

## 8. IS DISTINCT FROM

「紹介者が id 1 の顧客ではない人」を `referrer_id <> 1` で探すと、紹介者がいない（referrer_id が NULL の）顧客は含まれません。`NULL <> 1` が NULL になるからです。

NULL も「比べられる値」として扱いたいときは、`IS DISTINCT FROM` を使います。

| 式 | `a <> b` / `a = b` との違い |
|---|---|
| `a IS DISTINCT FROM b` | NULL でない値どうしなら `<>` と同じ。片方だけ NULL なら true、両方 NULL なら false |
| `a IS NOT DISTINCT FROM b` | NULL でない値どうしなら `=` と同じ。両方 NULL なら true、片方だけ NULL なら false |

```sql
SELECT 1 IS DISTINCT FROM NULL AS 片方がnull, NULL IS DISTINCT FROM NULL AS 両方がnull, 1 IS DISTINCT FROM 1 AS 等しい値;
```

実行結果:

```
 片方がnull | 両方がnull | 等しい値 
------------+------------+----------
 t          | f          | f
(1 row)
```

## 9. NULL と空文字列

空文字列 `''` は「長さ 0 の文字列」という**値**です。NULL とは違います。

```sql
SELECT '' IS NULL AS 空文字列はnullか, length('') AS 空文字列の長さ, length(NULL) AS nullの長さ;
```

実行結果:

```
 空文字列はnullか | 空文字列の長さ | nullの長さ 
------------------+----------------+------------
 f                |              0 |     (null)
(1 row)
```

- 空文字列の長さは 0 です。NULL の長さは NULL（不明）です。
- `WHERE 列 = ''` では NULL の行は選ばれず、`WHERE 列 IS NULL` では空文字列の行は選ばれません。

## 10. A5M2 での NULL の表示

A5M2 では、NULL は薄い色の `« NULL »` で表示され、空文字列は空欄です（0-4 で確認）。`« NULL »` は薄くて見落としやすいので、NULL かどうかが大事な場面では、`列 IS NULL` を列として表示すると確実です。

```sql
SELECT id, name, birth_date, birth_date IS NULL AS 未登録か FROM customers WHERE id IN (4, 5, 6);
```

実行結果:

```
 id |    name     | birth_date | 未登録か 
----+-------------+------------+----------
  4 | 高橋 美咲   | 1995-02-14 | f
  5 | 田中 一郎   | (null)     | t
  6 | 伊藤 さくら | 1988-06-30 | f
(3 rows)
```

## まとめ

- NULL は「値がない・不明」。0 や空文字列とは違う
- 比較演算子に NULL が入ると、結果は NULL（不明）になる。`= NULL` では NULL の行を取り出せない
- 条件は true・false・NULL の三値論理。WHERE は true の行だけを残す
- NULL の判定は `IS NULL` / `IS NOT NULL`
- 計算や `||` による連結に NULL が入ると、結果も NULL
- `COALESCE` は NULL を既定の値に置き換える。`NULLIF` は特定の値を NULL に変える（ゼロ除算の回避）
- NULL も比べたいときは `IS DISTINCT FROM` / `IS NOT DISTINCT FROM`

## 参照した公式ドキュメント

- Comparison Functions and Operators（比較演算子と NULL、`= NULL` を書かない理由、IS NULL、IS DISTINCT FROM）
  https://www.postgresql.org/docs/18/functions-comparison.html
- Logical Operators（三値論理、AND / OR / NOT の真理値表）
  https://www.postgresql.org/docs/18/functions-logical.html
- Conditional Expressions（COALESCE、NULLIF）
  https://www.postgresql.org/docs/18/functions-conditional.html
- SELECT（WHERE 句: 条件が true を返す行だけが残る）
  https://www.postgresql.org/docs/18/sql-select.html

計算・連結に NULL が入ったときの結果と、`length` の結果は、実行結果で確認したものです。
