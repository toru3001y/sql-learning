# 7-5 JSONB

## 学習目標

- json と jsonb の違いを説明し、jsonb を選べる
- `->` / `->>` / `#>` / `#>>` で値を取り出し、必要な型に変換できる
- 包含（`@>`）と存在（`?` / `?|` / `?&`）で行を絞り込める
- JSON の配列やオブジェクトを行に展開して集計できる
- jsonb を組み立て・更新できる
- JSON の null と SQL の NULL を区別できる
- どの項目を JSONB に入れ、どの項目を列にするかを判断できる

この章では、product_specs（商品の仕様）と app_events（アプリの操作ログ）を使います。列と JSON の中身の例は [サンプルのテーブル](../../sample-tables.md) を参照してください。

## 1. json と jsonb

| 型 | 保存のしかた |
|---|---|
| json | 入力した文字列をそのまま保存する。処理のたびに解析し直す。空白・キーの順序・重複したキーをそのまま残す |
| jsonb | 分解したバイナリ形式で保存する。入力は少し遅いが、処理はずっと速い。空白・キーの順序は残らず、重複したキーは最後の値だけが残る。インデックスを使える |

（公式ドキュメント「JSON Types」）

```sql
SELECT '{"b": 1, "a": 2, "a": 3}'::json AS json型,
       '{"b": 1, "a": 2, "a": 3}'::jsonb AS jsonb型;
```

実行結果:

```
          json型          |     jsonb型      
--------------------------+------------------
 {"b": 1, "a": 2, "a": 3} | {"a": 3, "b": 1}
(1 row)
```

- 公式ドキュメントでは、キーの順序に依存するなどの特別な事情がなければ、ほとんどのアプリケーションは jsonb を使うべきだとされています（同上）。この教材も jsonb を使います。

## 2. 値の取り出し

| 演算子 | 取り出すもの | 結果の型 |
|---|---|---|
| `jsonb -> 'キー'` | オブジェクトのキーの値 | jsonb |
| `jsonb ->> 'キー'` | オブジェクトのキーの値 | text |
| `jsonb -> 番号` / `->> 番号` | 配列の要素（0 から数える） | jsonb / text |
| `jsonb #> '{キー,キー}'` | パスで指定した値 | jsonb |
| `jsonb #>> '{キー,キー}'` | パスで指定した値 | text |

（公式ドキュメント「JSON Functions and Operators」）

```sql
SELECT product_id,
       specs -> 'layout'       AS layout_jsonb,
       specs ->> 'layout'      AS layout_text,
       specs -> 'colors' ->> 0 AS 最初の色,
       specs #>> '{battery,type}' AS 電池
FROM product_specs
WHERE product_id <= 4
ORDER BY product_id;
```

実行結果:

```
 product_id | layout_jsonb | layout_text | 最初の色 |  電池  
------------+--------------+-------------+----------+--------
          1 | "JIS"        | JIS         | 黒       | (null)
          2 | "JIS"        | JIS         | 黒       | 単3
          3 | "US"         | US          | 黒       | (null)
          4 | "JIS"        | JIS         | 白       | 内蔵
(4 rows)
```

- `->` の結果は jsonb なので、文字列は `"JIS"` のようにダブルクォート付きで表示されます。`->>` の結果は text です。
- キーがないとき（商品 1 と 3 の battery）は、エラーにならずに NULL が返ります（公式ドキュメント「JSON Functions and Operators」）。

### 型の変換

`->>` の結果は text です。数値として比べたり計算したりするには、型を変換します（1-5）。

```sql
SELECT product_id, specs ->> 'pages' AS pages, (specs ->> 'pages')::integer * 2 AS 二倍
FROM product_specs
WHERE specs ? 'pages'
ORDER BY product_id;
```

実行結果:

```
 product_id | pages | 二倍 
------------+-------+------
         17 | 320   |  640
         18 | 640   | 1280
         21 | 280   |  560
(3 rows)
```

- text のまま比べると、文字列としての比較になり、数値の大小とは結果が変わることがあります（演習の Q7-5-11）。

## 3. JSON の null と SQL の NULL

JSON の中の `null` は、SQL の NULL とは別のものです。`jsonb_typeof` は、JSON の null に対して `'null'` という文字列を返し、SQL の NULL に対しては NULL を返します（公式ドキュメント「JSON Functions and Operators」）。

```sql
SELECT product_id,
       specs -> 'dpi'               AS dpi_jsonb,
       specs ->> 'dpi'              AS dpi_text,
       jsonb_typeof(specs -> 'dpi') AS 型,
       specs ? 'dpi'                AS キーがある
FROM product_specs
WHERE product_id IN (1, 6, 7)
ORDER BY product_id;
```

実行結果:

```
 product_id | dpi_jsonb | dpi_text |   型   | キーがある 
------------+-----------+----------+--------+------------
          1 | (null)    | (null)   | (null) | f
          6 | 16000     | 16000    | number | t
          7 | null      | (null)   | null   | t
(3 rows)
```

- 商品 7 の dpi は JSON の null です。`->` では jsonb の `null`、`->>` では SQL の NULL になります。
- 商品 1 には dpi のキーがないので、`->` も `->>` も SQL の NULL です。
- `->>` の結果だけでは、「キーがない」と「値が JSON の null」を区別できません。区別するには、`?`（キーがあるか）や `jsonb_typeof` を使います。

## 4. 包含と存在

- `jsonb @> jsonb`: 左の値が、右の値を含んでいるか（包含）
- `jsonb ? 'キー'`: その文字列が、トップレベルのキーか配列の要素として存在するか
- `?|`: 配列で渡した文字列のどれかが存在するか。`?&`: すべてが存在するか

（公式ドキュメント「JSON Types」の jsonb Containment and Existence、「JSON Functions and Operators」）

```sql
SELECT product_id, specs ->> 'layout' AS layout, specs -> 'colors' AS colors
FROM product_specs
WHERE specs @> '{"wireless": true, "colors": ["白"]}'
ORDER BY product_id;
```

実行結果:

```
 product_id | layout |         colors         
------------+--------+------------------------
          4 | JIS    | ["白", "シルバー"]
          5 | (null) | ["黒", "白", "ピンク"]
(2 rows)
```

- 「wireless が true で、colors の配列に "白" を含む」商品です。包含では、配列の要素の順序は問われず、右側の配列の要素が左側の配列に含まれていれば一致します（公式ドキュメント「JSON Types」）。
- 存在の演算子 `?` が調べるのは**トップレベル**だけです。入れ子のオブジェクトの中のキー（battery の中の type など）は、`specs ? 'type'` では見つかりません（同上）。

## 5. 配列やオブジェクトを行に展開する

`jsonb_array_elements` は JSON の配列を、`jsonb_each` は JSON のオブジェクトを、1 要素 1 行に展開する関数です（公式ドキュメント「JSON Functions and Operators」）。

```sql
SELECT s.product_id, c.color
FROM product_specs AS s,
     jsonb_array_elements_text(s.specs -> 'colors') AS c (color)
WHERE s.product_id <= 3
ORDER BY s.product_id, c.color;
```

実行結果:

```
 product_id | color  
------------+--------
          1 | 白
          1 | 黒
          2 | 黒
          3 | グレー
          3 | 黒
(5 rows)
```

- `jsonb_array_elements_text` は、要素を text で返します（jsonb で返すのは `jsonb_array_elements`）。
- FROM に書いた関数の引数では、それより前に書いたテーブルの列（s.specs）を参照できます。本来は LATERAL というキーワードが必要な書き方ですが、関数の場合は省略できます（公式ドキュメント「Queries」の LATERAL Subqueries）。LATERAL は 7-4 で扱います。
- colors がない商品（書籍など）は、展開される行がないので結果に出ません。

## 6. jsonb を組み立てる

- `jsonb_build_object('キー', 値, 'キー', 値, ...)`: オブジェクトを作る
- `jsonb_agg(値)`: 集約関数。値を JSON の配列にまとめる

（公式ドキュメント「JSON Functions and Operators」「Aggregate Functions」）

```sql
SELECT category_id,
       jsonb_agg(jsonb_build_object('id', id, 'name', name, 'price', price) ORDER BY id) AS 商品
FROM products
WHERE category_id = 4
GROUP BY category_id;
```

実行結果:

```
 category_id |                                                                                                             商品                                                                                                             
-------------+------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
           4 | [{"id": 5, "name": "ワイヤレスマウス M1", "price": 3980}, {"id": 6, "name": "ゲーミングマウス G5", "price": 9800}, {"id": 7, "name": "トラックボール TB", "price": 7980}, {"id": 8, "name": "有線マウス W0", "price": 1000}]
(1 row)
```

- アプリに JSON で返す API の結果を、SQL で組み立てるときに使えます。

## 7. jsonb を更新する

| 書き方 | 内容 |
|---|---|
| `jsonb_set(値, '{パス}', 新しい値)` | パスの位置の値を置き換える（なければ追加する） |
| `値 \|\| '{"キー": 値}'` | オブジェクトを連結する。同じキーは右側の値になる |
| `値 - 'キー'` | キーを削除する |

（公式ドキュメント「JSON Functions and Operators」）

```sql
BEGIN;
UPDATE product_specs
SET specs = jsonb_set(specs, '{battery,hours}', '250') || '{"keys": 92}'
WHERE product_id = 4
RETURNING old.specs AS 変更前, new.specs AS 変更後;
ROLLBACK;
```

実行結果:

```
BEGIN
                                                          変更前                                                          |                                                          変更後                                                          
--------------------------------------------------------------------------------------------------------------------------+--------------------------------------------------------------------------------------------------------------------------
 {"keys": 91, "colors": ["白", "シルバー"], "layout": "JIS", "battery": {"type": "内蔵", "hours": 300}, "wireless": true} | {"keys": 92, "colors": ["白", "シルバー"], "layout": "JIS", "battery": {"type": "内蔵", "hours": 250}, "wireless": true}
(1 row)

UPDATE 1
ROLLBACK
```

- jsonb の中の一部だけを変えるときも、列の値全体を UPDATE で書き換えます。
- jsonb_set の新しい値は jsonb で渡すので、数値の 250 は `'250'` と書きます。文字列なら `'"250"'` です。

## 8. JSONB に入れるか、列にするか

公式ドキュメントでは、JSON は要件が変わりやすい環境では柔軟で便利だが、JSON の文書にもある程度決まった構造を持たせることが勧められています。構造が予測できると、問い合わせを書きやすくなるからです（「JSON Types」の Designing JSON Documents）。

この教材のテーブルで考えると、次のように分けられます。

| 項目 | 向いている置き場所 | 理由 |
|---|---|---|
| 商品ごとに項目が違う仕様（layout、pages など） | jsonb | カテゴリごとに列を作ると、ほとんどが NULL の列が増える |
| app_events の customer_id | 列 | 外部キー（4-2）で customers との整合を保てる。結合や絞り込みによく使う |
| 金額・数量など、集計や制約（CHECK）の対象 | 列 | 型と制約で守れる |

- jsonb の中の値には、NOT NULL・CHECK・外部キーといった制約を、列のようにそのまま付けることはできません。
- jsonb の検索を速くする GIN インデックスは、Phase 8 で扱います。

## まとめ

- JSON を保存するなら、ふつうは jsonb
- `->` は jsonb、`->>` は text を返す。数値として扱うなら型を変換する。キーがなければ NULL
- JSON の null と SQL の NULL は別。キーがないことと区別するには `?` や jsonb_typeof
- `@>` は包含、`?` / `?|` / `?&` はトップレベルのキーや要素の存在
- jsonb_array_elements / jsonb_each で行に展開する。FROM の関数からは前のテーブルの列を参照できる
- jsonb_build_object と jsonb_agg で JSON を組み立てる。jsonb_set・`||`・`-` で更新する
- 結合・制約・集計の対象になる項目は列にし、形が変わりやすい項目を jsonb に入れる

## 参照した公式ドキュメント

- JSON Types（json と jsonb、jsonb を勧めること、包含と存在、JSON の文書の設計）
  https://www.postgresql.org/docs/18/datatype-json.html
- JSON Functions and Operators（`->`・`->>`・`#>`・`#>>`、キーがないときは NULL、`?`・`?|`・`?&`・`||`・`-`、jsonb_set、jsonb_array_elements、jsonb_each、jsonb_build_object、jsonb_typeof）
  https://www.postgresql.org/docs/18/functions-json.html
- Aggregate Functions（jsonb_agg）
  https://www.postgresql.org/docs/18/functions-aggregate.html
- Queries: Table Expressions の LATERAL Subqueries（FROM の関数は LATERAL を省略できること）
  https://www.postgresql.org/docs/18/queries-table-expressions.html#QUERIES-LATERAL
- Lexical Structure の Operator Precedence（`->`・`?` と NOT の優先順位。解答で使用）
  https://www.postgresql.org/docs/18/sql-syntax-lexical.html
- Constraints の Foreign Keys（参照する列が NULL の行。解答の Q7-5-22 で使用）
  https://www.postgresql.org/docs/18/ddl-constraints.html
