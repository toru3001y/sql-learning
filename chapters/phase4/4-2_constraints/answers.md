# 4-2 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

DB に何も残らないように、解答は `BEGIN;` 〜 `ROLLBACK;` の中で実行しています。エラーが起きると、そのトランザクションでは ROLLBACK までほかの文を実行できない（4-1 の Q4-1-02）ので、エラーを確かめる文ごとにブロックを分けています。

## Q4-2-01 ★

```sql
BEGIN;
CREATE TABLE work_members (
    id   integer NOT NULL,
    name text    NOT NULL
);
INSERT INTO work_members (id) VALUES (1);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  null value in column "name" of relation "work_members" violates not-null constraint
DETAIL:  Failing row contains (1, null).
ROLLBACK
```

- 1 行目の `null value in column "name"` から、name の NOT NULL に違反したことが分かります。
- `DETAIL: Failing row contains (1, null).` は、追加しようとした行の値です。

## Q4-2-02 ★

```sql
BEGIN;
CREATE TABLE work_members (email text UNIQUE);
INSERT INTO work_members VALUES ('a@example.com');
INSERT INTO work_members VALUES ('a@example.com');
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
ERROR:  duplicate key value violates unique constraint "work_members_email_key"
DETAIL:  Key (email)=(a@example.com) already exists.
ROLLBACK
```

- 制約の名前は `work_members_email_key` です。名前を指定しないと、PostgreSQL が「テーブル名_列名_key」の形の名前を付けています（名前の付け方は、この実行結果から読み取ったものです）。
- `DETAIL` に、重複した値が表示されます。

## Q4-2-03 ★

```sql
BEGIN;
CREATE TABLE work_order_items (
    order_id integer,
    quantity integer CHECK (quantity > 0)
);
INSERT INTO work_order_items VALUES (1, 1);
SELECT * FROM work_order_items;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
 order_id | quantity 
----------+----------
        1 |        1
(1 row)

ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_order_items (
    order_id integer,
    quantity integer CHECK (quantity > 0)
);
INSERT INTO work_order_items VALUES (1, 0);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  new row for relation "work_order_items" violates check constraint "work_order_items_quantity_check"
DETAIL:  Failing row contains (1, 0).
ROLLBACK
```

- 数量 0 と -1 は `quantity > 0` が false なのでエラーです（-1 も同じエラーになります）。

## Q4-2-04 ★

```sql
BEGIN;
CREATE TABLE work_members (id integer PRIMARY KEY, name text);
INSERT INTO work_members VALUES (1, '山田');
INSERT INTO work_members VALUES (1, '鈴木');
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
ERROR:  duplicate key value violates unique constraint "work_members_pkey"
DETAIL:  Key (id)=(1) already exists.
ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_members (id integer PRIMARY KEY, name text);
INSERT INTO work_members VALUES (NULL, '佐藤');
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  null value in column "id" of relation "work_members" violates not-null constraint
DETAIL:  Failing row contains (null, 佐藤).
ROLLBACK
```

- 主キーは、UNIQUE（重複できない）と NOT NULL（NULL にできない）を合わせたものです（公式ドキュメント「Constraints」の Primary Keys）。1 つ目は UNIQUE の、2 つ目は NOT NULL の違反です。
- 主キーの制約の名前は、`work_members_pkey` になっています。

## Q4-2-05 ★

```sql
BEGIN;
CREATE TABLE work_categories (id integer PRIMARY KEY, name text NOT NULL);
CREATE TABLE work_items (
    id          integer PRIMARY KEY,
    category_id integer NOT NULL REFERENCES work_categories (id)
);
INSERT INTO work_categories VALUES (1, '文具');
INSERT INTO work_items VALUES (10, 1);
INSERT INTO work_items VALUES (11, 2);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
CREATE TABLE
INSERT 0 1
INSERT 0 1
ERROR:  insert or update on table "work_items" violates foreign key constraint "work_items_category_id_fkey"
DETAIL:  Key (category_id)=(2) is not present in table "work_categories".
ROLLBACK
```

- カテゴリ 1 は存在するので追加できます。カテゴリ 2 は存在しないので、外部キーの違反になります。
- 参照される側（work_categories）を先に作り、先に行を追加します。順序が逆だと、参照先がないのでエラーになります。

## Q4-2-06 ★

```sql
BEGIN;
INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price)
VALUES (1, 9, 1, 0, 1000);
ROLLBACK;
```

実行結果:

```
BEGIN
ERROR:  new row for relation "order_items" violates check constraint "order_items_quantity_check"
DETAIL:  Failing row contains (1, 9, 1, 0, 1000).
ROLLBACK
```

- `order_items_quantity_check` に違反しています。schema.sql の `quantity integer NOT NULL CHECK (quantity > 0)` の CHECK に、PostgreSQL が付けた名前です。

## Q4-2-07 ★★

```sql
BEGIN;
CREATE TABLE work_codes (code text UNIQUE);
INSERT INTO work_codes VALUES (NULL);
INSERT INTO work_codes VALUES (NULL);
SELECT count(*) FROM work_codes;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
INSERT 0 1
 count 
-------
     2
(1 row)

ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_codes (code text UNIQUE NULLS NOT DISTINCT);
INSERT INTO work_codes VALUES (NULL);
INSERT INTO work_codes VALUES (NULL);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
ERROR:  duplicate key value violates unique constraint "work_codes_code_key"
DETAIL:  Key (code)=(null) already exists.
ROLLBACK
```

- 既定の UNIQUE では、NULL どうしは等しいとみなされないので、NULL は何行でも入ります（公式ドキュメント「Constraints」の Unique Constraints）。
- `NULLS NOT DISTINCT` を付けると、NULL どうしも等しいとみなされ、2 行目の NULL がエラーになります（同上）。
- 1-3 の `IS NOT DISTINCT FROM` と同じ考え方です。

## Q4-2-08 ★★

```sql
BEGIN;
CREATE TABLE work_prices (price integer CHECK (price >= 0));
INSERT INTO work_prices VALUES (NULL);
SELECT * FROM work_prices;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
 price  
--------
 (null)
(1 row)

ROLLBACK
```

- NULL は追加できます。`NULL >= 0` は NULL になり、CHECK は、条件が true または NULL なら満たされたとみなすからです（公式ドキュメント「Constraints」の Check Constraints）。
- WHERE（true の行だけを残す）とは逆に、CHECK は「false でなければ通す」と覚えておきます。

```sql
BEGIN;
CREATE TABLE work_prices (price integer NOT NULL CHECK (price >= 0));
INSERT INTO work_prices VALUES (NULL);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  null value in column "price" of relation "work_prices" violates not-null constraint
DETAIL:  Failing row contains (null).
ROLLBACK
```

## Q4-2-09 ★★

```sql
BEGIN;
CREATE TABLE work_order_lines (
    order_id integer,
    line_no  integer,
    PRIMARY KEY (order_id, line_no)
);
INSERT INTO work_order_lines VALUES (1, 1);
INSERT INTO work_order_lines VALUES (1, 2);
INSERT INTO work_order_lines VALUES (1, 1);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
INSERT 0 1
ERROR:  duplicate key value violates unique constraint "work_order_lines_pkey"
DETAIL:  Key (order_id, line_no)=(1, 1) already exists.
ROLLBACK
```

- 複数の列の主キーは、列の後ろではなく、`PRIMARY KEY (order_id, line_no)` のように列の定義の後に書きます。
- (1, 1) と (1, 2) は、order_id は同じでも組み合わせが違うので追加できます。3 行目の (1, 1) は組み合わせが重複するのでエラーです。

## Q4-2-10 ★★

```sql
BEGIN;
DELETE FROM customers WHERE id = 1;
ROLLBACK;
```

実行結果:

```
BEGIN
ERROR:  update or delete on table "customers" violates foreign key constraint "customers_referrer_id_fkey" on table "customers"
DETAIL:  Key (id)=(1) is still referenced from table "customers".
ROLLBACK
```

```sql
BEGIN;
DELETE FROM customers WHERE id = 20;
SELECT count(*) FROM customers;
ROLLBACK;
```

実行結果:

```
BEGIN
DELETE 1
 count 
-------
    19
(1 row)

ROLLBACK
```

- 顧客 1 は、ほかの顧客の referrer_id（紹介者）から参照されているので削除できません（エラーの `customers_referrer_id_fkey`）。orders（注文）からも参照されていますが、エラーに表示されるのは 1 つの制約だけです。
- 顧客 20 は、どこからも参照されていないので削除できます（`DELETE 1`）。ROLLBACK で元に戻しています。
- 顧客 1 を削除するには、参照している行（注文の明細 → 注文 → 紹介された顧客の referrer_id）を先に削除または変更する必要があります。削除の順序は 4-4 で扱います。

## Q4-2-11 ★★

```sql
BEGIN;
CREATE TABLE work_prices (
    price integer CONSTRAINT price_must_be_positive CHECK (price > 0)
);
INSERT INTO work_prices VALUES (0);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  new row for relation "work_prices" violates check constraint "price_must_be_positive"
DETAIL:  Failing row contains (0).
ROLLBACK
```

```sql
BEGIN;
CREATE TABLE work_prices (price integer CHECK (price > 0));
INSERT INTO work_prices VALUES (0);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  new row for relation "work_prices" violates check constraint "work_prices_price_check"
DETAIL:  Failing row contains (0).
ROLLBACK
```

- 名前を付けると、エラーメッセージに `price_must_be_positive` と表示され、「価格は正の数」という規則に違反したことが名前から分かります。
- 名前を付けないと、`work_prices_price_check` のような、PostgreSQL が付けた名前になります。

## Q4-2-12 ★★

```sql
BEGIN;
CREATE TABLE work_discounts (
    price    integer,
    discount integer CHECK (discount >= 0),
    CHECK (discount <= price)
);
INSERT INTO work_discounts VALUES (1000, 1200);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  new row for relation "work_discounts" violates check constraint "work_discounts_check"
DETAIL:  Failing row contains (1000, 1200).
ROLLBACK
```

- 2 つの列を使う条件は、列の定義の後に `CHECK (discount <= price)` と独立して書きます（公式ドキュメント「Constraints」の Check Constraints）。
- 自動で付いた名前は `work_discounts_check` です。複数の列を使う CHECK には列名が入らないので、名前を付けておくと分かりやすくなります。

## Q4-2-13 ★★★

```sql
BEGIN;
CREATE TABLE work_reviews (
    id          integer PRIMARY KEY,
    customer_id bigint REFERENCES customers (id)
);
DROP TABLE order_items, orders, products, categories, customers, sales, stores, price_ranges, months, product_specs, app_events;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  cannot drop desired object(s) because other objects depend on them
DETAIL:  constraint work_reviews_customer_id_fkey on table work_reviews depends on table customers
HINT:  Use DROP ... CASCADE to drop the dependent objects too.
ROLLBACK
```

- サンプルのテーブルをまとめて削除しようとしても、customers は work_reviews の外部キーから参照されているので、DROP できません。外部キーで参照されているテーブルを DROP するには CASCADE が必要です（公式ドキュメント「DROP TABLE」）。
- 単に `DROP TABLE customers;` を実行すると、work_reviews がなくても orders から参照されているのでエラーになります。そのため、reset.sql と同じ「まとめて削除する」DROP で確かめています。
- reset.sql は、最初に `DROP TABLE IF EXISTS order_items, orders, ... customers, ...` を実行します。work_reviews が残っていると、この DROP がエラーになり、reset.sql はそこで止まります。reset.sql は 1 つのトランザクションなので、何も変更されません（0-3）。
- reset.sql を実行するには、先に `DROP TABLE work_reviews;` で自分のテーブルを削除します。
- `DROP TABLE customers CASCADE` にすれば DROP できますが、work_reviews の外部キーが消えます。reset.sql を書き換えて CASCADE を付けるのは避けてください。

## Q4-2-14 ★★★

```sql
BEGIN;
CREATE TABLE work_sales (
    id         integer PRIMARY KEY,
    sold_on    date    NOT NULL,
    quantity   integer NOT NULL CONSTRAINT quantity_positive CHECK (quantity >= 1),
    unit_price integer NOT NULL CONSTRAINT unit_price_not_negative CHECK (unit_price >= 0),
    payment    text    NOT NULL CONSTRAINT payment_valid CHECK (payment IN ('cash', 'card', 'qr')),
    discount   integer,
    CONSTRAINT discount_valid CHECK (discount >= 0 AND discount <= quantity * unit_price)
);
INSERT INTO work_sales VALUES (1, '2026-06-01', 2, 500, 'cash', NULL);
INSERT INTO work_sales VALUES (2, '2026-06-01', 1, 800, 'card', 100);
SELECT * FROM work_sales;
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
INSERT 0 1
INSERT 0 1
 id |  sold_on   | quantity | unit_price | payment | discount 
----+------------+----------+------------+---------+----------
  1 | 2026-06-01 |        2 |        500 | cash    |   (null)
  2 | 2026-06-01 |        1 |        800 | card    |      100
(2 rows)

ROLLBACK
```

違反する行の例（payment が規則にない値）:

```sql
BEGIN;
CREATE TABLE work_sales (
    id         integer PRIMARY KEY,
    sold_on    date    NOT NULL,
    quantity   integer NOT NULL CONSTRAINT quantity_positive CHECK (quantity >= 1),
    unit_price integer NOT NULL CONSTRAINT unit_price_not_negative CHECK (unit_price >= 0),
    payment    text    NOT NULL CONSTRAINT payment_valid CHECK (payment IN ('cash', 'card', 'qr')),
    discount   integer,
    CONSTRAINT discount_valid CHECK (discount >= 0 AND discount <= quantity * unit_price)
);
INSERT INTO work_sales VALUES (3, '2026-06-01', 1, 800, 'point', NULL);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  new row for relation "work_sales" violates check constraint "payment_valid"
DETAIL:  Failing row contains (3, 2026-06-01, 1, 800, point, null).
ROLLBACK
```

違反する行の例（discount が金額を超える）:

```sql
BEGIN;
CREATE TABLE work_sales (
    id         integer PRIMARY KEY,
    sold_on    date    NOT NULL,
    quantity   integer NOT NULL CONSTRAINT quantity_positive CHECK (quantity >= 1),
    unit_price integer NOT NULL CONSTRAINT unit_price_not_negative CHECK (unit_price >= 0),
    payment    text    NOT NULL CONSTRAINT payment_valid CHECK (payment IN ('cash', 'card', 'qr')),
    discount   integer,
    CONSTRAINT discount_valid CHECK (discount >= 0 AND discount <= quantity * unit_price)
);
INSERT INTO work_sales VALUES (4, '2026-06-01', 1, 800, 'cash', 900);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  new row for relation "work_sales" violates check constraint "discount_valid"
DETAIL:  Failing row contains (4, 2026-06-01, 1, 800, cash, 900).
ROLLBACK
```

- 規則ごとに名前を付けたので、どの規則に違反したかがエラーメッセージから分かります。
- discount は任意なので NOT NULL を付けていません。discount が NULL の行は、CHECK の条件が NULL になって通ります（Q4-2-08）。「記録する場合は」という規則に合っています。
- discount_valid は、ほかの列（quantity、unit_price）を使うので、列の後ろではなく、列の定義の後に表制約として書いています。列の後ろに書く CHECK（列制約）は、その列の値だけを参照すべきで、複数の列を参照する式は表制約に書く、とされています（公式ドキュメント「CREATE TABLE」）。
- ほかの規則（id の重複、sold_on の NULL、quantity の 0、unit_price の負の数）も、同じように 1 つずつ確かめられます。
