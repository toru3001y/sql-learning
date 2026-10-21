# 4-2 制約（NOT NULL / UNIQUE / CHECK / PRIMARY KEY / FOREIGN KEY）

## 学習目標

- 5 種類の制約を、テーブルの定義に書ける
- 制約に違反したときのエラーメッセージから、どの制約に違反したかを読み取れる
- UNIQUE と CHECK が NULL をどう扱うかを説明できる
- 外部キーで参照されている行を削除できない理由を説明できる
- 自分のテーブルからサンプルのテーブルを参照すると、reset.sql が止まる理由を説明できる

進め方は、4-1 の「この Phase の進め方」と同じです。`answers.md` の実行結果は `BEGIN;` 〜 `ROLLBACK;` の中で取っています。

## 1. NOT NULL

NOT NULL は、列に NULL を入れられないようにする制約です（公式ドキュメント「Constraints」の Not-Null Constraints）。

```sql
BEGIN;
CREATE TABLE work_members (
    id   integer NOT NULL,
    name text    NOT NULL,
    memo text
);
INSERT INTO work_members (id, memo) VALUES (1, 'name を省略');
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  null value in column "name" of relation "work_members" violates not-null constraint
DETAIL:  Failing row contains (1, null, name を省略).
ROLLBACK
```

- name を省略すると、DEFAULT がないので NULL が入ろうとして、エラーになります（4-1 の 5 節）。
- エラーの `DETAIL` に、違反した行（Failing row）が表示されます。

## 2. UNIQUE

UNIQUE は、列（または列の組み合わせ）の値が、テーブルの中で重複しないようにする制約です。

```sql
BEGIN;
CREATE TABLE work_members (
    id    integer,
    email text UNIQUE
);
INSERT INTO work_members VALUES (1, 'a@example.com');
INSERT INTO work_members VALUES (2, 'a@example.com');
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

- エラーメッセージの `work_members_email_key` が、違反した制約の名前です。名前を指定しなかったので、PostgreSQL が付けた名前です（公式ドキュメント「Constraints」）。

### UNIQUE と NULL

既定では、NULL どうしは等しいとみなされないので、UNIQUE の列にも NULL は何行でも入ります（公式ドキュメント「Constraints」の Unique Constraints）。

- `UNIQUE NULLS NOT DISTINCT` と書くと、NULL どうしも等しいとみなし、NULL は 1 行までになります（同上。演習の Q4-2-07）。
- 公式ドキュメントでは、UNIQUE での NULL の扱いは SQL 標準では実装に任されていて、他のデータベースでは動作が違うことがあるので注意するよう書かれています。

## 3. CHECK

CHECK は、行ごとに条件を満たすことを求める制約です。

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

- 数量が 0 の明細を拒否しています（サンプルの order_items にも同じ CHECK があります）。
- CHECK は、条件が **true または NULL** なら満たされたとみなされます。そのため、NULL は CHECK では防げません。NULL も防ぎたいなら NOT NULL を合わせて付けます（公式ドキュメント「Constraints」の Check Constraints。演習の Q4-2-08）。
- 複数の列を使った条件（`CHECK (discount <= price)` など）は、列の後ろ（列制約）ではなく、列の定義の後に独立して（表制約として）書きます。列制約の CHECK はその列の値だけを参照すべき、とされています（公式ドキュメント「CREATE TABLE」。演習の Q4-2-12）。

## 4. PRIMARY KEY

PRIMARY KEY（主キー）は、UNIQUE と NOT NULL を合わせたものです。行を一意に識別する列に付けます。

- 主キーを付けると、その列に一意の B-tree インデックスが自動で作られ、NOT NULL になります。1 つのテーブルに主キーは 1 つだけです（公式ドキュメント「Constraints」の Primary Keys）。
- 複数の列を組み合わせた主キーも作れます。order_items の主キーは `(order_id, line_no)` です（演習の Q4-2-09）。
- 公式ドキュメントでは、PostgreSQL は強制しないものの、どのテーブルにも主キーを付けるのが通常はよいとされています。

## 5. FOREIGN KEY（外部キー）

外部キーは、列の値が、別のテーブルのある行の値と一致することを求める制約です（公式ドキュメント「Constraints」の Foreign Keys）。

```sql
BEGIN;
CREATE TABLE work_categories (
    id   integer PRIMARY KEY,
    name text NOT NULL
);
CREATE TABLE work_items (
    id          integer PRIMARY KEY,
    category_id integer NOT NULL REFERENCES work_categories (id)
);
INSERT INTO work_categories VALUES (1, '文具');
INSERT INTO work_items VALUES (10, 1);
INSERT INTO work_items VALUES (11, 99);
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
DETAIL:  Key (category_id)=(99) is not present in table "work_categories".
ROLLBACK
```

- 存在しないカテゴリ（99）を参照しようとすると、エラーになります。

参照されている行を削除しようとしても、エラーになります。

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

- 顧客 1 は、ほかの顧客（2 と 6）の referrer_id（紹介者）から参照されているので、削除できません。エラーの制約の名前 `customers_referrer_id_fkey` が、customers 自身の外部キーであることを示しています。顧客 1 は orders からも参照されていますが、エラーに表示されるのは 1 つの制約だけです。
- 何も指定しないときの削除の動作（ON DELETE）は NO ACTION で、参照している行が残っていれば、ふつうはエラーになります（公式ドキュメント「Constraints」の Foreign Keys）。
- 参照している行も一緒に削除する `ON DELETE CASCADE` などの動作は、Phase 5 で扱います。

## 6. 制約に名前を付ける

`CONSTRAINT 名前` を付けると、制約に名前を付けられます。名前を付けなければ、PostgreSQL が名前を付けます（公式ドキュメント「Constraints」）。

```sql
BEGIN;
CREATE TABLE work_prices (
    price integer CONSTRAINT price_must_be_positive CHECK (price > 0)
);
INSERT INTO work_prices VALUES (-1);
ROLLBACK;
```

実行結果:

```
BEGIN
CREATE TABLE
ERROR:  new row for relation "work_prices" violates check constraint "price_must_be_positive"
DETAIL:  Failing row contains (-1).
ROLLBACK
```

- エラーメッセージに、付けた名前が表示されます。名前から、どの業務ルールに違反したかが分かります。
- アプリでは、エラーメッセージの制約の名前で、利用者に返すメッセージを切り替えることがあります（Phase 10 で扱います）。

## 7. サンプルのテーブルを参照するときの注意

自分で作ったテーブルから、サンプルのテーブル（customers など）を外部キーで参照すると、そのサンプルのテーブルを DROP できなくなります。外部キーで参照されているテーブルを DROP するには、CASCADE が必要だからです（公式ドキュメント「DROP TABLE」）。

次の例では、reset.sql と同じ DROP（サンプルのテーブルをまとめて削除）を実行しています。サンプルのテーブルどうしの参照は、まとめて削除するので問題になりませんが、work_reviews からの参照が残るのでエラーになります。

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

- エラーの DETAIL に、work_reviews の外部キーが customers に依存していることが表示されています。
- reset.sql は、この DROP を実行してから作り直します。自分のテーブルが customers などを参照していると、reset.sql はこのエラーで止まり、何も変更されません（0-3）。
- サンプルのテーブルを参照するテーブルを作ったら、reset.sql を実行する前に、そのテーブルを DROP してください。

## まとめ

- NOT NULL: NULL を入れられない
- UNIQUE: 重複させない。NULL は何行でも入る（`NULLS NOT DISTINCT` で 1 行まで）
- CHECK: 条件が true または NULL なら通る。NULL も防ぐなら NOT NULL と組み合わせる
- PRIMARY KEY: UNIQUE + NOT NULL。1 テーブルに 1 つ
- FOREIGN KEY: 参照先に存在する値だけを入れられる。参照されている行は、そのままでは削除できない
- 制約に名前を付けると、エラーメッセージから違反した規則が分かる
- サンプルのテーブルを参照する自分のテーブルは、reset.sql の前に DROP する

## 参照した公式ドキュメント

- Constraints（NOT NULL、UNIQUE と NULL、NULLS NOT DISTINCT、CHECK と NULL、PRIMARY KEY、FOREIGN KEY、ON DELETE の既定、制約の名前）
  https://www.postgresql.org/docs/18/ddl-constraints.html
- DROP TABLE（外部キーで参照されているテーブルの削除には CASCADE が必要）
  https://www.postgresql.org/docs/18/sql-droptable.html
- CREATE TABLE（列制約の CHECK はその列だけを参照し、複数の列は表制約で参照すること）
  https://www.postgresql.org/docs/18/sql-createtable.html
