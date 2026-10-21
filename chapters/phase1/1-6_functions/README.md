# 1-6 文字列・数値・日付時刻の関数

## 学習目標

- 文字列の加工（大文字・小文字、長さ、分割、置換、連結）ができる
- 数値の端数処理（四捨五入・切り捨て・切り上げ）を、関数で明示的に書ける
- 日付時刻の切り詰め・取り出し・差の計算・書式の整形ができる
- timestamptz を扱う関数の結果が、セッションのタイムゾーンで変わることを説明できる

関数の一覧は膨大です。この章では、アプリケーション開発でよく使うものに絞ります。ほかの関数は、公式ドキュメントの各ページで探してください（末尾の「参照した公式ドキュメント」）。

## 1. 文字列の関数

| 関数 | 内容 | 例 → 結果 |
|---|---|---|
| `lower(文字列)` / `upper(文字列)` | 小文字 / 大文字にする | `lower('TOM')` → `tom` |
| `length(文字列)` | 文字数 | `length('jose')` → `4` |
| `substring(文字列 FROM 開始 FOR 文字数)` | 一部を取り出す | `substring('Thomas' FROM 2 FOR 3)` → `hom` |
| `split_part(文字列, 区切り, n)` | 区切りで分けて n 番目を返す | `split_part('a,b,c', ',', 2)` → `b` |
| `replace(文字列, 元, 先)` | すべての「元」を「先」に置き換える | `replace('abcabc', 'b', 'X')` → `aXcaXc` |
| `trim(文字列)` | 前後の空白を取り除く | `trim('  a  ')` → `a` |
| `concat(値, 値, ...)` | 連結する。**NULL は無視する** | `concat('a', NULL, 'b')` → `ab` |

表の例は、次の SQL で確かめられます。

```sql
SELECT lower('TOM') AS lower, length('jose') AS length, substring('Thomas' FROM 2 FOR 3) AS substring, split_part('a,b,c', ',', 2) AS split_part, replace('abcabc', 'b', 'X') AS replace, '[' || trim('  a  ') || ']' AS trim, concat('a', NULL, 'b') AS concat;
```

実行結果:

```
 lower | length | substring | split_part | replace | trim | concat 
-------+--------+-----------+------------+---------+------+--------
 tom   |      4 | hom       | b          | aXcaXc  | [a]  | ab
(1 row)
```

商品名で試すと、次のようになります。

```sql
SELECT name, upper(name) AS 大文字, length(name) AS 文字数, replace(name, ' ', '_') AS 空白を置換 FROM products WHERE id IN (9, 12, 19);
```

実行結果:

```
              name              |             大文字             | 文字数 |           空白を置換           
--------------------------------+--------------------------------+--------+--------------------------------
 USB-C ケーブル 1m              | USB-C ケーブル 1M              |     13 | USB-C_ケーブル_1m
 Lightning - usb-c 変換ケーブル | LIGHTNING - USB-C 変換ケーブル |     24 | Lightning_-_usb-c_変換ケーブル
 Java 設計パターン              | JAVA 設計パターン              |     11 | Java_設計パターン
(3 rows)
```

- `length` は、バイト数ではなく**文字数**を返します。日本語の 1 文字も 1 と数えます。
- 公式ドキュメントでは、lower・upper・substring・trim などは標準 SQL の関数の表に、split_part・concat・replace などは「その他の文字列関数」の表に分けて載っています。

### `||` と concat の違い

`||` は、どれか 1 つでも NULL があると結果が NULL になります（1-3）。concat は NULL を無視して連結します。

```sql
SELECT 'a' || NULL || 'b' AS 連結演算子, concat('a', NULL, 'b') AS concat関数;
```

実行結果:

```
 連結演算子 | concat関数 
------------+------------
 (null)     | ab
(1 row)
```

## 2. 数値の関数（端数処理）

| 関数 | 内容 | 例 → 結果 |
|---|---|---|
| `round(値)` | 四捨五入して整数に。numeric では、ちょうど .5 は 0 から遠い方へ | `round(42.5)` → `43` |
| `round(値, 桁)` | 小数点以下の桁で四捨五入（桁が負なら整数部分で） | `round(42.4382, 2)` → `42.44` |
| `trunc(値)` / `trunc(値, 桁)` | 0 の方向へ切り捨て | `trunc(-42.8)` → `-42` |
| `ceil(値)` | その値以上で最小の整数（切り上げ） | `ceil(42.2)` → `43` |
| `floor(値)` | その値以下で最大の整数 | `floor(-42.8)` → `-43` |
| `mod(y, x)` | 余り | `mod(9, 4)` → `1` |

```sql
SELECT round(42.5) AS round, round(-42.5) AS 負のround, trunc(-42.8) AS trunc, floor(-42.8) AS floor, round(1234.56, -1) AS 十の位で丸め;
```

実行結果:

```
 round | 負のround | trunc | floor | 十の位で丸め 
-------+-----------+-------+-------+--------------
    43 |       -43 |   -42 |   -43 |         1230
(1 row)
```

- 負の数では、trunc（0 の方向へ）と floor（小さい方へ）の結果が違います。
- 1-5 で見たとおり、numeric を integer に変換しても四捨五入されます。ただし、端数の処理は **round / trunc / ceil で明示的に書く**ほうが、読み手に意図が伝わります。

## 3. 日付時刻の関数

### date_trunc: 切り詰める

`date_trunc('単位', 日時)` は、指定した単位より細かい部分を切り捨てます。単位には `'year'`・`'month'`・`'day'`・`'hour'` などを使います。

```sql
SELECT date_trunc('month', timestamp '2026-02-14 20:00') AS 月初, date_trunc('day', timestamp '2026-02-14 20:00') AS その日の0時;
```

実行結果:

```
        月初         |     その日の0時     
---------------------+---------------------
 2026-02-01 00:00:00 | 2026-02-14 00:00:00
(1 row)
```

`timestamp '...'` は、文字列を timestamp 型の定数として書く書き方です。公式ドキュメントでは、型を指定した定数の書き方として `型 '文字列'`、`'文字列'::型`、`CAST('文字列' AS 型)` の 3 つが挙げられています（`型 '文字列'` は、定数にしか使えません）。

### EXTRACT: 一部を取り出す

`EXTRACT(単位 FROM 日時)` で、年・月・日・時などを数値として取り出せます。`dow` は曜日で、日曜が 0、土曜が 6 です。

```sql
SELECT EXTRACT(year FROM date '2026-02-14') AS 年, EXTRACT(month FROM date '2026-02-14') AS 月, EXTRACT(dow FROM date '2026-02-14') AS 曜日;
```

実行結果:

```
  年  | 月 | 曜日 
------+----+------
 2026 |  2 |    6
(1 row)
```

2026 年 2 月 14 日は土曜日なので、dow は 6 です。

### 差と age

- timestamp や timestamptz どうしを引き算すると、**interval**（時間の長さ）になります。
- `age(日時1, 日時2)` は、差を「〇 years 〇 mons 〇 days」のように年・月・日で表します。

```sql
SELECT timestamp '2026-02-16 10:00' - timestamp '2026-02-14 20:00' AS 差, age(date '2026-09-25', date '2000-01-01') AS 年齢の計算;
```

実行結果:

```
       差       |       年齢の計算        
----------------+-------------------------
 1 day 14:00:00 | 26 years 8 mons 24 days
(1 row)
```

`age(日時)` のように引数を 1 つだけ渡すと、現在の日付からの差になります。実行する日によって結果が変わるので、この教材の演習では、基準の日付を固定して渡します。

### to_char: 書式を整えて文字列にする

| パターン | 意味 |
|---|---|
| `YYYY` / `MM` / `DD` | 年（4 桁） / 月（01〜12） / 日（01〜31） |
| `HH24` / `MI` | 時（00〜23） / 分（00〜59） |
| `9` / `0` | 数字の位置（`0` は先頭の 0 も表示する） |
| `,` | 3 桁ごとの区切り |
| `FM` | 先頭の空白や 0 を詰める（fill mode） |

```sql
SELECT to_char(timestamp '2026-02-14 20:05', 'YYYY/MM/DD HH24:MI') AS 日時, to_char(24800, '999,999') AS "数値_FMなし", to_char(24800, 'FM999,999') AS "数値_FMあり";
```

実行結果:

```
       日時       | 数値_FMなし | 数値_FMあり 
------------------+-------------+-------------
 2026/02/14 20:05 |   24,800    | 24,800
(1 row)
```

FM がないと、パターンの桁数に合わせて先頭に空白が入ります。

## 4. timestamptz とセッションのタイムゾーン

timestamptz を扱う関数や変換（date_trunc、to_char、`::date` など）は、**セッションのタイムゾーン**で計算します。公式ドキュメントでも、date_trunc について、timestamptz の入力は既定で現在の TimeZone の設定を基準に切り詰める、と説明されています。

0-3 で shop DB のタイムゾーンの既定値を Asia/Tokyo にしたので、日本時間の日付・月で計算されます。

### AT TIME ZONE: 別のタイムゾーンで見た日時

`timestamptz の値 AT TIME ZONE 'タイムゾーン'` は、「そのタイムゾーンで見たときの日時」を、タイムゾーンなしの timestamp として返します。

customers の id 9（小林 大輔）は、日本時間の 2024 年 7 月 1 日 0 時 30 分に登録しています。

```sql
SELECT id, registered_at, registered_at AT TIME ZONE 'UTC' AS "UTCで見た日時", to_char(registered_at, 'YYYY-MM') AS 登録月_日本時間, to_char(registered_at AT TIME ZONE 'UTC', 'YYYY-MM') AS "登録月_UTC" FROM customers WHERE id = 9;
```

実行結果:

```
 id |     registered_at      |    UTCで見た日時    | 登録月_日本時間 | 登録月_UTC 
----+------------------------+---------------------+-----------------+------------
  9 | 2024-07-01 00:30:00+09 | 2024-06-30 15:30:00 | 2024-07         | 2024-06
(1 row)
```

同じ登録日時でも、日本時間では 7 月、UTC では 6 月の登録になります。月別の集計（Phase 2）をするとき、どのタイムゾーンで区切るかによって結果が変わります。

### SET と RESET

`SET TimeZone = '...'` で、今のセッションのタイムゾーンを一時的に変えられます。

- 効果はセッションが終わるまで続きます。
- `RESET TimeZone` で既定値に戻せます。
- 公式ドキュメントでは、RESET で戻る既定値は「そのセッションで SET をしなかった場合の値」と説明されています。DB ごとの設定（0-3 の `ALTER DATABASE`）があれば、その値に戻ります。

A5M2 は、接続している間、同じセッションで SQL を実行します（0-4 で、複数の SQL をまたいで A5M2 のセッションの pid が 406 のままだったことを確認）。そのため、A5M2 で SET を実行すると、接続を切るまでその設定が残ります。試した後は、必ず `RESET TimeZone` を実行してください（演習 Q1-6-13）。

## まとめ

- 文字列: lower / upper / length / substring / split_part / replace / trim / concat。concat は NULL を無視する
- 数値: round（四捨五入。numeric の .5 は 0 から遠い方）、trunc（0 の方向へ切り捨て）、ceil / floor
- 日付時刻: date_trunc（切り詰め）、EXTRACT（取り出し）、引き算（interval）、age、to_char（書式）
- 現在の日付に依存する関数（引数 1 つの age、now など）は、結果が実行日で変わる
- timestamptz の計算はセッションのタイムゾーンが基準。別のタイムゾーンで見るには AT TIME ZONE
- SET で変えたタイムゾーンは RESET で戻す

## 参照した公式ドキュメント

- String Functions and Operators（lower、upper、length、substring、split_part、replace、trim、concat）
  https://www.postgresql.org/docs/18/functions-string.html
- Lexical Structure（型を指定した定数の書き方）
  https://www.postgresql.org/docs/18/sql-syntax-lexical.html
- Mathematical Functions and Operators（round、trunc、ceil、floor、mod）
  https://www.postgresql.org/docs/18/functions-math.html
- Date/Time Functions and Operators（date_trunc、EXTRACT、age、引き算、AT TIME ZONE）
  https://www.postgresql.org/docs/18/functions-datetime.html
- Data Type Formatting Functions（to_char とテンプレートパターン）
  https://www.postgresql.org/docs/18/functions-formatting.html
- SET（セッションの間続く）
  https://www.postgresql.org/docs/18/sql-set.html
- RESET（既定値の意味）
  https://www.postgresql.org/docs/18/sql-reset.html
