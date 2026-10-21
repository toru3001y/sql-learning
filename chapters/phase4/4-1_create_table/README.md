# 4-1 CREATE TABLE と主要データ型の選び方

## 学習目標

- CREATE TABLE でテーブルを作り、DROP TABLE で削除できる
- text と varchar(n) の違いを説明できる
- 金額に浮動小数点型を使わない理由を説明し、integer / bigint / numeric を選べる
- timestamp と timestamptz の違いを説明できる
- DEFAULT で、値を省略したときの値を決められる

## この Phase の進め方（Phase 4 共通）

Phase 4 では、テーブルやデータを変更します。学習用 DB を壊さないように、次の決まりで進めます。

- **自分で作るテーブル**は、名前を `work_` で始めます（例: `work_products`）。章の最後に DROP TABLE で削除します。
- **サンプルのテーブルを変更する**ときは、次の順に実行します。
  1. 変更する行を、同じ WHERE の SELECT で確認する（件数も見る）
  2. `BEGIN;` を実行する
  3. 変更の SQL を実行する
  4. SELECT で結果を確認する
  5. `ROLLBACK;` を実行して、変更を取り消す
- A5M2 では、`BEGIN;` を実行しなければ、変更はすぐに確定します（0-4 で確認）。`BEGIN;` を忘れて確定してしまったときは、0-3 の手順で `reset.sql` を実行して、サンプルのデータを元に戻します。
- A5M2 のカーソル位置の実行（`Ctrl+Enter`）は 1 文ずつなので、`BEGIN;` などは 1 文ずつ実行します。

`answers.md` の実行結果は、`BEGIN;` から `ROLLBACK;` までをまとめて psql で実行したものです。`BEGIN`、`CREATE TABLE`、`INSERT 0 1`、`ROLLBACK` のような行は、psql がそれぞれの文の完了を表示したものです（A5M2 では表示のされ方が違います）。

## 1. CREATE TABLE

```sql
CREATE TABLE テーブル名 (
    列名 型 [制約] [DEFAULT 値],
    ...
);
```

```sql
BEGIN;
CREATE TABLE work_products (
    id    integer,
    name  text,
    price integer
);
INSERT INTO work_products (id, name, price) VALUES (1, 'ボールペン', 120);
SELECT * FROM work_products;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
 id |    name    | price 
----+------------+-------
  1 | ボールペン |   120
(1 row)

ROLLBACK
```

- 制約（NOT NULL・PRIMARY KEY など）は 4-2、自動採番（IDENTITY）は 4-3、INSERT は 4-4 で詳しく扱います。この章では、型と DEFAULT に絞ります。
- 上の例は `ROLLBACK;` で終えているので、work_products は残りません。PostgreSQL では、CREATE TABLE も ROLLBACK で取り消されます（演習の Q4-1-13）。

## 2. 文字列の型: text と varchar(n)

| 型 | 内容 |
|---|---|
| text | 長さの上限なし |
| varchar(n) | n 文字まで。超えるとエラー |
| char(n) | n 文字の固定長。足りない分は空白で埋める |

- 公式ドキュメントでは、この 3 つの型に性能の差はない（char(n) の空白の分の容量と、長さの確認の処理を除く）とされています。char(n) は、他のデータベースでは性能上の利点があることがありますが、PostgreSQL にはそうした利点はなく、たいてい 3 つの中で最も遅い、とも書かれています（公式ドキュメント「Character Types」）。
- 上限を決める業務上の理由がなければ、text を使います。上限がないことをはっきり示したいときに、決めた根拠のない長さの上限を付けるのは避けるよう勧められています（同上）。
- 上限が業務の規則として決まっているなら、varchar(n) か、text と CHECK 制約（4-2）で表します。

```sql
BEGIN;
CREATE TABLE work_codes (code varchar(5));
INSERT INTO work_codes VALUES ('ABCDEF');
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  value too long for type character varying(5)
ROLLBACK
```

- 6 文字は varchar(5) に入らないのでエラーになります。自動で切り詰められることはありません（公式ドキュメント「Character Types」）。

## 3. 数値の型

| 型 | 範囲・精度 | 用途 |
|---|---|---|
| integer | -2147483648 〜 +2147483647 | 数量・金額（円）など、多くの整数 |
| bigint | 約 ±922 京 | 件数が増え続ける id など |
| numeric(p, s) | 指定した桁数で正確 | 小数を含む金額・レート |
| real / double precision | 不正確（近似値） | 測定値など、誤差を許せる値 |

- integer は、範囲・容量・性能の釣り合いが最もよく、一般的な選択です。integer の範囲で足りないときに bigint を使います（公式ドキュメント「Numeric Types」）。
- 範囲を超える値を入れようとするとエラーになります（同上。演習の Q4-1-09）。
- 浮動小数点型（real / double precision）は不正確で、金額のように正確な値と計算が必要なときは numeric を使うよう、公式ドキュメントに書かれています。

```sql
SELECT 0.1::double precision + 0.2::double precision AS 浮動小数点,
       0.1::numeric + 0.2::numeric AS numeric;
```

実行結果:

```
     浮動小数点      | numeric 
---------------------+---------
 0.30000000000000004 |     0.3
(1 row)
```

- double precision では、0.1 + 0.2 が 0.3 になりません。0.1 や 0.2 は 2 進数で正確に表せないためです。
- この教材のテーブルでは、金額を円単位の integer で持っています。円未満を扱わないなら integer、扱うなら numeric を選びます。

## 4. 日時の型: timestamp と timestamptz

| 型 | 内容 |
|---|---|
| timestamp（timestamp without time zone） | タイムゾーンを持たない日時。入力にタイムゾーンが書いてあっても無視する |
| timestamptz（timestamp with time zone） | 入力を UTC に変換して保存し、表示するときはセッションのタイムゾーンに変換する |

- timestamp の入力にタイムゾーンを書いても、何も言わずに無視されます（公式ドキュメント「Date/Time Types」）。
- timestamptz は、入力のタイムゾーン（書いていなければセッションの TimeZone）を使って UTC に変換して保存し、元のタイムゾーンは残しません。表示するときは、セッションのタイムゾーンに変換します（同上）。
- 単に `timestamp` と書くと timestamp without time zone になります。`timestamptz` という書き方は PostgreSQL の拡張です（同上）。

```sql
SELECT timestamp '2026-01-01 10:00+00' AS timestamp型,
       timestamptz '2026-01-01 10:00+00' AS timestamptz型;
```

実行結果:

```
     timestamp型     |     timestamptz型      
---------------------+------------------------
 2026-01-01 10:00:00 | 2026-01-01 19:00:00+09
(1 row)
```

- 同じ「UTC の 10 時」を入力しても、timestamp は +00 を無視して 10:00 のまま、timestamptz は日本時間の 19:00 として表示されます（shop DB のセッションは Asia/Tokyo。1-6）。
- 「いつ起きたか」という時点を記録する列（注文日時など）には、timestamptz を使うのが基本です。この教材の ordered_at や registered_at も timestamptz です。

## 5. DEFAULT

列に DEFAULT を付けると、INSERT でその列を省略したときに、その値が入ります。DEFAULT を付けていない列の既定値は NULL です（公式ドキュメント「Default Values」）。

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

- status は DEFAULT の 'todo'、note は DEFAULT がないので NULL になっています。
- DEFAULT には式も書けます。式は、テーブルを作ったときではなく、行を追加するたびに評価されます。登録日時の列に `DEFAULT now()` を付けると、行を追加した時刻が入ります（公式ドキュメント「Default Values」の例は CURRENT_TIMESTAMP）。

## 6. DROP TABLE

`DROP TABLE テーブル名` でテーブルを削除します。データも一緒に消えます。

- `DROP TABLE IF EXISTS テーブル名` と書くと、テーブルがなくてもエラーになりません（演習の Q4-1-06）。
- サンプルのテーブル（customers など）は DROP しないでください。消してしまったときは、`reset.sql` で作り直せます。

## まとめ

- 自分で作るテーブルは `work_` で始め、最後に DROP する。サンプルのデータの変更は `BEGIN;` 〜 `ROLLBACK;` の中で試す
- 文字列は、上限を決める理由がなければ text。varchar(n) は超えるとエラー
- 整数は integer が基本、足りなければ bigint。金額など正確さが必要な小数は numeric。浮動小数点型は近似値
- 時点を記録するなら timestamptz。timestamp は入力のタイムゾーンを無視する
- DEFAULT は、値を省略したときの値。付けなければ NULL

## 参照した公式ドキュメント

- Character Types（text・varchar(n)・char(n)、性能の差、長さを超えたときのエラー）
  https://www.postgresql.org/docs/18/datatype-character.html
- Numeric Types（整数型の範囲、integer が一般的な選択であること、浮動小数点型が不正確であること、numeric の丸め）
  https://www.postgresql.org/docs/18/datatype-numeric.html
- Date/Time Types（timestamp と timestamptz の入力と保存・表示、timestamptz は PostgreSQL の拡張）
  https://www.postgresql.org/docs/18/datatype-datetime.html
- Default Values（DEFAULT、既定値は NULL、式は行の追加のたびに評価）
  https://www.postgresql.org/docs/18/ddl-default.html
- DROP TABLE
  https://www.postgresql.org/docs/18/sql-droptable.html
