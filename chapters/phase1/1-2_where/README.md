# 1-2 WHERE と比較・論理演算子、LIKE / BETWEEN / IN

## 学習目標

- WHERE で、条件に合う行だけを取り出せる
- AND / OR / NOT の優先順位を理解し、括弧を使って意図どおりの条件を書ける
- BETWEEN・IN・LIKE を使い分けられる。BETWEEN が両端を含むことを説明できる
- LIKE で `%` や `_` そのものを検索するときに、エスケープできる
- 日時の範囲を、取りこぼしのない形で指定できる

## 1. WHERE の基本

`SELECT 列 FROM テーブル WHERE 条件;` と書くと、条件が真（true）になる行だけが結果に残ります。

```sql
SELECT id, name, parent_id FROM categories WHERE parent_id = 2;
```

実行結果:

```
 id |    name    | parent_id 
----+------------+-----------
  3 | キーボード |         2
  4 | マウス     |         2
  5 | ケーブル   |         2
(3 rows)
```

- 文字列や日付の値は、シングルクォートで囲みます（`prefecture = '東京都'`、`birth_date < '1980-01-01'`）。
- 公式ドキュメントでは、WHERE について "A row satisfies the condition if it returns true" と説明されています。条件が真（true）になる行だけが残り、偽（false）の行も NULL（不明）の行も、結果には残りません。NULL が絡む条件は 1-3 で詳しく扱います。

## 2. 比較演算子

| 演算子 | 意味 |
|---|---|
| `=` | 等しい |
| `<>` または `!=` | 等しくない |
| `<` / `>` | より小さい / より大きい |
| `<=` / `>=` | 以下 / 以上 |

- 「等しくない」は、標準 SQL の書き方が `<>` です。
- `!=` は `<>` の別名で、構文を解析するごく早い段階で `<>` に変換されます。
- この教材では `<>` を使います。

日付の列も、同じ演算子で比べられます。

```sql
SELECT id, name, birth_date FROM customers WHERE birth_date < '1980-01-01';
```

実行結果:

```
 id |   name    | birth_date 
----+-----------+------------
  3 | 佐藤 健   | 1978-11-25
 12 | 山本 真理 | 1975-07-22
 16 | 木村 修   | 1968-01-15
(3 rows)
```

## 3. AND / OR / NOT と優先順位

| 演算子 | 意味 |
|---|---|
| `条件1 AND 条件2` | 両方とも真のとき真 |
| `条件1 OR 条件2` | どちらかが真のとき真 |
| `NOT 条件` | 真と偽を反転する |

**優先順位は NOT → AND → OR の順**です（公式ドキュメントの演算子の優先順位の表より）。AND は OR より先に結び付きます。

```sql
SELECT true OR false AND false AS 括弧なし, (true OR false) AND false AS 括弧あり;
```

実行結果:

```
 括弧なし | 括弧あり 
----------+----------
 t        | f
(1 row)
```

- 括弧なしの式は、AND が先に計算されて `true OR (false AND false)` → `true OR false` → `true` になります。
- 括弧ありの式は、`true AND false` → `false` です。
- `true` / `false` は、真偽値（boolean 型）の定数です。

AND と OR を混ぜるときは、優先順位に頼らずに**括弧を付けて**、意図をはっきりさせてください（演習 Q1-2-08）。

## 4. BETWEEN

`a BETWEEN x AND y` は、`a >= x AND a <= y` と同じ意味です。**両端の値を含みます**。

```sql
SELECT id, name, birth_date FROM customers WHERE birth_date BETWEEN '1990-01-01' AND '1999-12-31';
```

実行結果:

```
 id |   name    | birth_date 
----+-----------+------------
  2 | 鈴木 花子 | 1992-08-03
  4 | 高橋 美咲 | 1995-02-14
 10 | 加藤 愛   | 1997-03-08
 11 | 吉田 拓海 | 1990-12-31
 15 | 佐藤 健   | 1999-10-04
 17 | 林 結衣   | 1994-04-01
(6 rows)
```

- 1990-12-31 生まれの顧客（id 11）も含まれています。
- 否定は `NOT BETWEEN` です。
- 小さい方の値を AND の左側に書きます。
  - `BETWEEN 5000 AND 1000` のように逆に書くと、範囲が空になります。
  - 公式ドキュメントには、左右を自動で入れ替える `BETWEEN SYMMETRIC` も載っています。

## 5. IN

`a IN (値1, 値2, ...)` は、`a = 値1 OR a = 値2 OR ...` の短縮形です。

```sql
SELECT id, name FROM categories WHERE id IN (3, 4, 5);
```

実行結果:

```
 id |    name    
----+------------
  3 | キーボード
  4 | マウス
  5 | ケーブル
(3 rows)
```

- 否定の `a NOT IN (値1, 値2, ...)` は、`a <> 値1 AND a <> 値2 AND ...` の短縮形です。
- リストの中に NULL がある場合、NOT IN は思ったとおりに動きません。これは 1-3 と 3-5 で扱います。

## 6. LIKE と ILIKE

LIKE は、文字列がパターンに合うかを調べます。パターンには、次の 2 つの特別な文字を使えます。

| 文字 | 意味 |
|---|---|
| `%` | 0 文字以上の任意の文字列 |
| `_` | 任意の 1 文字 |

LIKE のパターンは、**文字列全体**に対して照合されます。「どこかに含む」を調べたいときは、前後に `%` を付けます（`'%foo%'`）。

```sql
SELECT id, email FROM customers WHERE email LIKE '%@example.jp';
```

実行結果:

```
 id |          email           
----+--------------------------
  2 | hanako.suzuki@example.jp
  5 | ichiro.tanaka@example.jp
 10 | ai.kato@example.jp
 14 | hina.inoue@example.jp
 15 | ken.sato2@example.jp
 19 | mizuki.mori@example.jp
(6 rows)
```

- `yumi.nakamura@Example.JP`（id 8）は含まれていません。LIKE は大文字と小文字を区別するからです。

**ILIKE**（PostgreSQL 拡張）を使うと、大文字と小文字を区別せずに照合します。

```sql
SELECT id, email FROM customers WHERE email ILIKE '%@example.jp';
```

実行結果:

```
 id |          email           
----+--------------------------
  2 | hanako.suzuki@example.jp
  5 | ichiro.tanaka@example.jp
  8 | yumi.nakamura@Example.JP
 10 | ai.kato@example.jp
 14 | hina.inoue@example.jp
 15 | ken.sato2@example.jp
 19 | mizuki.mori@example.jp
(7 rows)
```

- 公式ドキュメントでは、ILIKE について "This is not in the SQL standard but is a PostgreSQL extension." と書かれています。
- ほかのデータベースでも動く書き方にしたい場合は、1-6 で扱う `lower()` で小文字にそろえてから LIKE を使う方法があります。

## 7. `%` と `_` そのものを検索する（エスケープ）

`%` や `_` そのものを検索したいときは、直前に**エスケープ文字**を置きます。

- エスケープ文字は、既定ではバックスラッシュ `\` です。
- `ESCAPE '文字'` を付けると、エスケープ文字を変えられます。

```sql
SELECT 'a_b' LIKE 'a\_b' AS 既定のエスケープ, 'a_b' LIKE 'a#_b' ESCAPE '#' AS "ESCAPE句", 'axb' LIKE 'a_b' AS エスケープなし;
```

実行結果:

```
 既定のエスケープ | ESCAPE句 | エスケープなし 
------------------+----------+----------------
 t                | t        | t
(1 row)
```

3 つ目では `_` が任意の 1 文字として扱われるので、`axb` も一致します。

## 8. 日時の範囲を指定する

timestamptz の列を日付の文字列と比べるとき、次の 2 点に注意が必要です。

- タイムゾーンを書いていない文字列は、セッションのタイムゾーン（この教材では Asia/Tokyo。0-3 で設定）の時刻として解釈されます。
- 日付だけの文字列は、その日の 0 時 0 分として扱われます。

次の SQL で確かめられます（`::timestamptz` は型を変換する書き方で、1-5 で扱います）。

```sql
SELECT '2025-10-01'::timestamptz AS 日付だけの文字列;
```

実行結果:

```
    日付だけの文字列    
------------------------
 2025-10-01 00:00:00+09
(1 row)
```

```sql
SELECT id, ordered_at FROM orders WHERE ordered_at >= '2026-06-20';
```

実行結果:

```
 id |       ordered_at       
----+------------------------
 59 | 2026-06-23 21:50:00+09
 60 | 2026-06-29 10:15:00+09
(2 rows)
```

「6 月 20 日以降」は `>= '2026-06-20'`（6 月 20 日 0 時以降）と書けます。

ある月の注文を取り出すときは、**「月初以上、翌月初未満」**（`>= '2025-10-01' AND < '2025-11-01'`）の形で書きます（演習 Q1-2-11）。

`BETWEEN '2025-10-01' AND '2025-10-31'` と書くと、10 月 31 日 0 時までしか含まれません。31 日の昼の注文は取りこぼします。

## まとめ

- WHERE の条件が真になる行だけが残る。偽と NULL の行は残らない
- 優先順位は NOT → AND → OR。AND と OR を混ぜるときは括弧を付ける
- BETWEEN は両端を含む。IN は `=` を OR でつないだものの短縮形
- LIKE の `%` は 0 文字以上、`_` は 1 文字。大文字と小文字を区別しないときは ILIKE（PostgreSQL 拡張）
- `%` や `_` そのものは、`\` でエスケープする（`ESCAPE` 句で変更できる）
- 日時の範囲は「以上・未満」で書く

## 参照した公式ドキュメント

- SELECT（WHERE 句: 条件が true を返す行だけが残る）
  https://www.postgresql.org/docs/18/sql-select.html
- Comparison Functions and Operators（比較演算子、`!=` は `<>` の別名、BETWEEN、BETWEEN SYMMETRIC）
  https://www.postgresql.org/docs/18/functions-comparison.html
- Lexical Structure（演算子の優先順位の表）
  https://www.postgresql.org/docs/18/sql-syntax-lexical.html
- Row and Array Comparisons（IN / NOT IN と NULL）
  https://www.postgresql.org/docs/18/functions-comparisons.html
- Pattern Matching（LIKE、`%` と `_`、エスケープ、ESCAPE 句、ILIKE は PostgreSQL 拡張）
  https://www.postgresql.org/docs/18/functions-matching.html
- Date/Time Types（タイムゾーンのない入力はセッションの TimeZone として解釈される）
  https://www.postgresql.org/docs/18/datatype-datetime.html
