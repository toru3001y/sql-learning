# 7-5 解答・解説

実行結果は、コンテナ内の psql で取得したものです（PostgreSQL 18.6、`\pset null '(null)'`、TimeZone は Asia/Tokyo）。A5M2 の表示との違いは [サンプルのテーブル](../../sample-tables.md) を参照してください。

## Q7-5-01 ★

```sql
SELECT product_id, specs ->> 'layout' AS layout
FROM product_specs
WHERE specs ? 'layout'
ORDER BY product_id;
```

実行結果:

```
 product_id | layout 
------------+--------
          1 | JIS
          2 | JIS
          3 | US
          4 | JIS
(4 rows)
```

- `specs ? 'layout'` で、layout のキーを持つ行に絞っています。
- 別解: `WHERE specs ->> 'layout' IS NOT NULL`。ただし、この書き方では、値が JSON の null の行も除かれます（README の 3 節）。

## Q7-5-02 ★

```sql
SELECT specs -> 'pages' AS arrow, pg_typeof(specs -> 'pages') AS arrowの型,
       specs ->> 'pages' AS double_arrow, pg_typeof(specs ->> 'pages') AS double_arrowの型
FROM product_specs
WHERE product_id = 17;
```

実行結果:

```
 arrow | arrowの型 | double_arrow | double_arrowの型 
-------+-----------+--------------+------------------
 320   | jsonb     | 320          | text
(1 row)
```

- `->` は jsonb、`->>` は text を返します（公式ドキュメント「JSON Functions and Operators」）。
- 表示はどちらも 320 ですが、型が違います。jsonb の 320 は、そのままでは integer と比べたり計算したりできません。

## Q7-5-03 ★

```sql
SELECT id, payload ->> 'keyword' AS keyword
FROM app_events
WHERE event_type = 'search'
ORDER BY id;
```

実行結果:

```
 id |    keyword     
----+----------------
  2 | キーボード
  9 | マウス
 11 | トラックボール
 14 | HDMI
 16 | キーボード
 23 | ケーブル
 28 | PostgreSQL
 30 | トラックボール
 36 | 炭酸水
 38 | コーヒー
(10 rows)
```

## Q7-5-04 ★

```sql
SELECT id, payload #>> '{filters,price_max}' AS price_max
FROM app_events
WHERE event_type = 'search'
ORDER BY id;
```

実行結果:

```
 id | price_max 
----+-----------
  2 | 15000
  9 | (null)
 11 | (null)
 14 | 2000
 16 | 10000
 23 | 2000
 28 | (null)
 30 | (null)
 36 | 3000
 38 | (null)
(10 rows)
```

- `#>> '{filters,price_max}'` は、`payload -> 'filters' ->> 'price_max'` と同じです。
- filters に price_max がない検索や、filters 自体がない検索（id 38）は、エラーにならずに NULL になります（公式ドキュメント「JSON Functions and Operators」）。

## Q7-5-05 ★

```sql
SELECT s.product_id, p.name
FROM product_specs AS s
JOIN products AS p ON p.id = s.product_id
WHERE s.specs @> '{"wireless": true}'
ORDER BY s.product_id;
```

実行結果:

```
 product_id |        name         
------------+---------------------
          2 | 静音キーボード S2
          4 | 薄型キーボード L4
          5 | ワイヤレスマウス M1
          7 | トラックボール TB
(4 rows)
```

- 別解: `WHERE (s.specs ->> 'wireless')::boolean`。ただし、wireless のキーがない行は NULL になり、WHERE で除かれます。

## Q7-5-06 ★

```sql
SELECT product_id, specs -> 'battery' AS battery
FROM product_specs
WHERE specs ? 'battery'
ORDER BY product_id;
```

実行結果:

```
 product_id |            battery             
------------+--------------------------------
          2 | {"type": "単3", "count": 2}
          4 | {"type": "内蔵", "hours": 300}
          5 | {"type": "単3", "count": 1}
(3 rows)
```

- battery の値はオブジェクトなので、`->` で jsonb のまま取り出しています。
- 電池の種類だけがほしければ、`specs #>> '{battery,type}'` です。

## Q7-5-07 ★

```sql
SELECT product_id, specs -> 'colors' AS colors
FROM product_specs
WHERE specs -> 'colors' ? '白'
ORDER BY product_id;
```

実行結果:

```
 product_id |         colors         
------------+------------------------
          1 | ["黒", "白"]
          4 | ["白", "シルバー"]
          5 | ["黒", "白", "ピンク"]
(3 rows)
```

- `?` は、配列の要素として文字列が存在するかも調べます（公式ドキュメント「JSON Types」の jsonb Containment and Existence）。`specs -> 'colors'` で配列を取り出してから、`? '白'` で調べています。`->` と `?` は同じ優先順位で左から結び付くので、`(specs -> 'colors') ? '白'` の意味になります（公式ドキュメント「Lexical Structure」の Operator Precedence）。
- 別解: `WHERE specs @> '{"colors": ["白"]}'`（包含。README の 4 節）。
- 典型的な誤答: `WHERE specs ? '白'`。`?` はトップレベルだけを調べるので、specs のトップレベルのキーに「白」はなく、0 行になります。

```sql
SELECT product_id
FROM product_specs
WHERE specs ? '白';
```

実行結果:

```
 product_id 
------------
(0 rows)
```

## Q7-5-08 ★

```sql
SELECT id, event_type, payload
FROM app_events
WHERE NOT payload ? 'customer_id'
ORDER BY id;
```

実行結果:

```
 id | event_type |                                payload                                 
----+------------+------------------------------------------------------------------------
  8 | page_view  | {"path": "/", "referrer": null}
  9 | search     | {"filters": {"wireless": true}, "keyword": "マウス", "results": 2}
 10 | page_view  | {"path": "/products/5", "referrer": "search"}
 11 | search     | {"filters": {}, "keyword": "トラックボール", "results": 1}
 12 | page_view  | {"path": "/products/7", "referrer": "search"}
 26 | page_view  | {"path": "/products/18", "referrer": "sns"}
 27 | page_view  | {"path": "/products/17", "referrer": "recommend"}
 28 | search     | {"filters": {"format": "電子"}, "keyword": "PostgreSQL", "results": 1}
(8 rows)
```

- `NOT (payload ? 'customer_id')` の意味です。`?` は演算子の優先順位の表で「その他の演算子」にあたり、NOT より先に結び付きます（公式ドキュメント「Lexical Structure」の Operator Precedence）。迷うときは括弧を付けます。

## Q7-5-09 ★

```sql
SELECT jsonb_typeof(specs -> 'wireless') AS wireless,
       jsonb_typeof(specs -> 'dpi')      AS dpi,
       jsonb_typeof(specs -> 'buttons')  AS buttons,
       jsonb_typeof(specs -> 'colors')   AS colors
FROM product_specs
WHERE product_id = 7;
```

実行結果:

```
 wireless | dpi  | buttons | colors 
----------+------+---------+--------
 boolean  | null | number  | array
(1 row)
```

- jsonb_typeof は、object・array・string・number・boolean・null のどれかを返します（公式ドキュメント「JSON Functions and Operators」）。
- dpi は JSON の null なので `null` という文字列です。SQL の NULL ではありません（psql の NULL の表示 `(null)` と区別してください）。

## Q7-5-10 ★★

```sql
SELECT s.product_id, p.name, (s.specs ->> 'pages')::integer AS ページ数
FROM product_specs AS s
JOIN products AS p ON p.id = s.product_id
WHERE (s.specs ->> 'pages')::integer >= 300
ORDER BY ページ数 DESC;
```

実行結果:

```
 product_id |        name         | ページ数 
------------+---------------------+----------
         18 | PostgreSQL 徹底解説 |      640
         17 | SQL 実践入門        |      320
(2 rows)
```

- `->>` の結果（text）を integer に変換してから比べています。
- pages がない商品は、`->>` が NULL になり、変換しても NULL なので、WHERE で除かれます。

## Q7-5-11 ★★

```sql
SELECT product_id, specs ->> 'volume_ml' AS volume_ml
FROM product_specs
WHERE specs ->> 'volume_ml' >= '1000';
```

実行結果:

```
 product_id | volume_ml 
------------+-----------
         24 | 500
         26 | 2000
         28 | 500
(3 rows)
```

- 2000ml の商品 26 は出ていますが、500ml の商品 24 と 28 も出ています。
- `->>` の結果は text なので、`'500' >= '1000'` は文字列の比較になります。文字列は先頭の文字から比べるので、'5' が '1' より後ろにある '500' の方が大きいと判定されます（1-4 の文字列の並び順）。

```sql
SELECT product_id, (specs ->> 'volume_ml')::integer AS volume_ml
FROM product_specs
WHERE (specs ->> 'volume_ml')::integer >= 1000;
```

実行結果:

```
 product_id | volume_ml 
------------+-----------
         26 |      2000
(1 row)
```

- 数値として比べるには、integer に変換します。
- 別解: `WHERE (specs -> 'volume_ml') >= '1000'::jsonb`。jsonb どうしの比較では、数値の値は数値の比較の規則で比べられます（公式ドキュメント「JSON Types」の jsonb の順序）。ただし、jsonb の比較には「オブジェクト > 配列 > 真偽値 > 数値 > 文字列 > null」のように型ごとの順序もあり（同上）、意図しない型が混ざると分かりにくい結果になります。明示的に数値に変換する方を勧めます。

## Q7-5-12 ★★

```sql
SELECT product_id,
       CASE WHEN NOT specs ? 'dpi' THEN '項目なし'
            WHEN jsonb_typeof(specs -> 'dpi') = 'null' THEN '未公表'
            ELSE specs ->> 'dpi'
       END AS "dpi の状態"
FROM product_specs
WHERE product_id BETWEEN 5 AND 8
ORDER BY product_id;
```

実行結果:

```
 product_id | dpi の状態 
------------+------------
          5 | 1600
          6 | 16000
          7 | 未公表
(3 rows)
```

- `?` でキーの有無を、jsonb_typeof で JSON の null かどうかを判定しています（README の 3 節）。
- 商品 8 は product_specs に行がないので、結果に出ません。
- 別名に空白を含むので、ダブルクォートで囲んでいます（1-1）。

## Q7-5-13 ★★

```sql
SELECT c.color, count(*) AS 商品数
FROM product_specs AS s,
     jsonb_array_elements_text(s.specs -> 'colors') AS c (color)
GROUP BY c.color
ORDER BY 商品数 DESC, c.color;
```

実行結果:

```
  color   | 商品数 
----------+--------
 黒       |      6
 白       |      3
 グレー   |      1
 シルバー |      1
 ピンク   |      1
(5 rows)
```

- 1 商品が複数の色を持つので、展開すると 1 商品が色の数だけの行になります。それを色でグループ化しています。
- colors がない商品は、展開される行がないので数えられません（README の 5 節）。

## Q7-5-14 ★★

```sql
SELECT event_type,
       count(*) AS 件数,
       count(*) FILTER (WHERE payload ? 'customer_id') AS ログインあり
FROM app_events
GROUP BY event_type
ORDER BY 件数 DESC, event_type;
```

実行結果:

```
    event_type    | 件数 | ログインあり 
------------------+------+--------------
 add_to_cart      |   11 |           11
 search           |   10 |            7
 page_view        |    9 |            4
 login            |    5 |            5
 purchase         |    3 |            3
 logout           |    1 |            1
 remove_from_cart |    1 |            1
(7 rows)
```

- FILTER（2-1）の条件にも、jsonb の演算子を書けます。

## Q7-5-15 ★★

```sql
SELECT payload ->> 'keyword' AS keyword,
       count(*) AS 回数,
       round(avg((payload ->> 'results')::integer), 1) AS 平均件数
FROM app_events
WHERE event_type = 'search'
GROUP BY payload ->> 'keyword'
ORDER BY 回数 DESC, keyword;
```

実行結果:

```
    keyword     | 回数 | 平均件数 
----------------+------+----------
 キーボード     |    2 |      2.5
 トラックボール |    2 |      1.0
 HDMI           |    1 |      1.0
 PostgreSQL     |    1 |      1.0
 ケーブル       |    1 |      4.0
 コーヒー       |    1 |      1.0
 マウス         |    1 |      2.0
 炭酸水         |    1 |      1.0
(8 rows)
```

- GROUP BY にも、`payload ->> 'keyword'` のような式を書けます（2-2）。

## Q7-5-16 ★★

```sql
SELECT (payload ->> 'customer_id')::bigint AS customer_id,
       jsonb_agg((payload -> 'product_id') ORDER BY occurred_at) AS 追加した商品
FROM app_events
WHERE event_type = 'add_to_cart'
GROUP BY (payload ->> 'customer_id')::bigint
ORDER BY customer_id;
```

実行結果:

```
 customer_id |  追加した商品   
-------------+-----------------
           8 | [9, 12]
          10 | [11, 2, 29, 20]
          15 | [3, 25]
          17 | [7]
          19 | [28, 25]
(5 rows)
```

- jsonb_agg にも、string_agg（2-2）と同じように、引数の中に ORDER BY を書いて順序を決められます（公式ドキュメント「Aggregate Functions」）。
- customer_id を bigint に変換してからグループ化・並べ替えしています。text のままだと、'10' が '8' より前に並びます（Q7-5-11 と同じ理由）。

## Q7-5-17 ★★

```sql
SELECT jsonb_build_object('id', id, 'name', name, 'price', price) AS 商品
FROM products
WHERE category_id = 9
ORDER BY id;
```

実行結果:

```
                              商品                              
----------------------------------------------------------------
 {"id": 23, "name": "果汁100%オレンジジュース", "price": 180}
 {"id": 24, "name": "緑茶 500ml", "price": 150}
 {"id": 25, "name": "ドリップコーヒー 10袋", "price": 980}
 {"id": 26, "name": "ミネラルウォーター 2L 6本", "price": 1080}
 {"id": 27, "name": "エナジードリンク 250ml", "price": 220}
 {"id": 28, "name": "炭酸水 500ml 24本", "price": 2380}
(6 rows)
```

- jsonb のオブジェクトのキーの順序は、入力の順序ではなく、jsonb の内部の順序で表示されます。jsonb はキーの順序を保存しません（公式ドキュメント「JSON Types」）。

## Q7-5-18 ★★

```sql
BEGIN;
UPDATE product_specs
SET specs = (specs || '{"keys": 109, "weight_g": 980}') - 'switch'
WHERE product_id = 1
RETURNING old.specs AS 変更前, new.specs AS 変更後;
ROLLBACK;
```

実行結果:

```
BEGIN
                                           変更前                                            |                                           変更後                                           
---------------------------------------------------------------------------------------------+--------------------------------------------------------------------------------------------
 {"keys": 108, "colors": ["黒", "白"], "layout": "JIS", "switch": "赤軸", "wireless": false} | {"keys": 109, "colors": ["黒", "白"], "layout": "JIS", "weight_g": 980, "wireless": false}
(1 row)

UPDATE 1
ROLLBACK
```

- `||` でオブジェクトを連結すると、同じキー（keys）は右側の値で上書きされ、ないキー（weight_g）は追加されます（公式ドキュメント「JSON Functions and Operators」）。
- `- 'switch'` で、switch のキーを削除しています。
- RETURNING の old / new（4-5）で、変更の前後を 1 文で確かめています。

## Q7-5-19 ★★★

```sql
SELECT (e.payload ->> 'order_id')::bigint AS order_id,
       (i.item ->> 'product_id')::bigint  AS product_id,
       (i.item ->> 'quantity')::integer   AS quantity,
       (i.item ->> 'unit_price')::integer AS unit_price
FROM app_events AS e,
     jsonb_array_elements(e.payload -> 'items') AS i (item)
WHERE e.event_type = 'purchase'
ORDER BY order_id, product_id;
```

実行結果:

```
 order_id | product_id | quantity | unit_price 
----------+------------+----------+------------
       58 |          3 |        1 |      12800
       58 |         25 |        3 |        980
       59 |          2 |        1 |       9800
       59 |         11 |        1 |       1480
       59 |         20 |        1 |       2800
       60 |          7 |        2 |       7980
(6 rows)
```

```sql
WITH event_items AS (
    SELECT (e.payload ->> 'order_id')::bigint AS order_id,
           (i.item ->> 'product_id')::bigint  AS product_id,
           (i.item ->> 'quantity')::integer   AS quantity,
           (i.item ->> 'unit_price')::integer AS unit_price
    FROM app_events AS e,
         jsonb_array_elements(e.payload -> 'items') AS i (item)
    WHERE e.event_type = 'purchase'
),
db_items AS (
    SELECT order_id, product_id, quantity, unit_price
    FROM order_items
    WHERE order_id BETWEEN 58 AND 60
)
SELECT 'ログにだけある' AS 違い, * FROM (SELECT * FROM event_items EXCEPT SELECT * FROM db_items) AS a
UNION ALL
SELECT 'DB にだけある', * FROM (SELECT * FROM db_items EXCEPT SELECT * FROM event_items) AS b;
```

実行結果:

```
 違い | order_id | product_id | quantity | unit_price 
------+----------+------------+----------+------------
(0 rows)
```

- 0 行なので、ログの明細と、DB の明細は一致しています。
- items の要素はオブジェクトなので、jsonb_array_elements で jsonb のまま展開し、`->>` で各キーを取り出して型を変換しています。
- EXCEPT を両方向で行い、UNION ALL でつないでいます（3-6 の Q3-6-13 と同じ形）。

## Q7-5-20 ★★★

```sql
WITH added AS (
    SELECT (payload ->> 'customer_id')::bigint AS customer_id,
           (payload ->> 'product_id')::bigint  AS product_id
    FROM app_events
    WHERE event_type = 'add_to_cart'
),
removed AS (
    SELECT (payload ->> 'customer_id')::bigint AS customer_id,
           (payload ->> 'product_id')::bigint  AS product_id
    FROM app_events
    WHERE event_type = 'remove_from_cart'
),
purchased AS (
    SELECT (e.payload ->> 'customer_id')::bigint AS customer_id,
           (i.item ->> 'product_id')::bigint     AS product_id
    FROM app_events AS e,
         jsonb_array_elements(e.payload -> 'items') AS i (item)
    WHERE e.event_type = 'purchase'
)
SELECT customer_id, product_id FROM added
EXCEPT
SELECT customer_id, product_id FROM removed
EXCEPT
SELECT customer_id, product_id FROM purchased
ORDER BY customer_id, product_id;
```

実行結果:

```
 customer_id | product_id 
-------------+------------
           8 |          9
           8 |         12
          19 |         25
          19 |         28
(4 rows)
```

- 「追加した」から「削除した」と「購入した」を EXCEPT で引いています。EXCEPT は左から順に処理されます（3-6 の README の 5 節）。
- 顧客 8 は、カートに追加しただけで購入していません（いわゆる「カゴ落ち」）。顧客 19 も、購入のイベントがありません。
- 顧客 10 の商品 29 は、カートから削除したので、結果に出ません。

## Q7-5-21 ★★★

```sql
SELECT f.key AS フィルタ, count(*) AS 回数
FROM app_events AS e,
     jsonb_each(e.payload -> 'filters') AS f
WHERE e.event_type = 'search'
GROUP BY f.key
ORDER BY 回数 DESC, フィルタ;
```

実行結果:

```
 フィルタ  | 回数 
-----------+------
 price_max |    5
 wireless  |    3
 format    |    1
 pack      |    1
(4 rows)
```

- jsonb_each は、オブジェクトを key と value の 2 列の行に展開します（公式ドキュメント「JSON Functions and Operators」）。
- filters が空のオブジェクト（`{}`）の検索は、展開される行がないので数えられません。filters がない検索（id 38）は、`payload -> 'filters'` が NULL になり、やはり行がありません。どちらも「フィルタを使っていない」ものとして、自然に除かれています。

## Q7-5-22 ★★★

customer_id を payload に入れていることの問題点:

- 外部キーを付けられないので、存在しない顧客の id が入っても防げません（4-2）。
- 型が決まっていないので、数値のつもりが文字列（`"15"`）で入ることも防げません。取り出すたびに型を変換する必要があります。
- 顧客で結合・絞り込みするたびに、`(payload ->> 'customer_id')::bigint` と書く必要があり、読みにくく、間違えやすくなります。
- 列なら、B-tree インデックスで顧客ごとの検索を速くできます（Phase 8）。

列として追加する手順（4-7 の「NULL を許して追加 → UPDATE → 制約」）:

```sql
BEGIN;
ALTER TABLE app_events ADD COLUMN customer_id bigint;
UPDATE app_events SET customer_id = (payload ->> 'customer_id')::bigint;
ALTER TABLE app_events ADD CONSTRAINT app_events_customer_id_fkey
    FOREIGN KEY (customer_id) REFERENCES customers (id);
SELECT count(*) AS 全体, count(customer_id) AS 顧客あり FROM app_events;
ROLLBACK;
```

実行結果:

```
BEGIN
ALTER TABLE
UPDATE 40
ALTER TABLE
 全体 | 顧客あり 
------+----------
   40 |       32
(1 row)

ROLLBACK
```

- ログインしていない操作があるので、customer_id は NOT NULL にはしません。参照する列が NULL の行は、外部キーを満たさなくてよいとされています（公式ドキュメント「Constraints」の Foreign Keys）。そのため、NULL の行があっても外部キーを追加できます。
- payload の customer_id は、列に移した後は削除して（`payload - 'customer_id'`）、二重に持たないようにするのが一般的です。
- ROLLBACK しているので、app_events は元のままです。
