-- 7-5 JSONB 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase7\7-5_jsonb\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q7-5-01
SELECT product_id, specs ->> 'layout' AS layout
FROM product_specs
WHERE specs ? 'layout'
ORDER BY product_id;

-- Q7-5-02
SELECT specs -> 'pages' AS arrow, pg_typeof(specs -> 'pages') AS arrowの型,
       specs ->> 'pages' AS double_arrow, pg_typeof(specs ->> 'pages') AS double_arrowの型
FROM product_specs
WHERE product_id = 17;

-- Q7-5-03
SELECT id, payload ->> 'keyword' AS keyword
FROM app_events
WHERE event_type = 'search'
ORDER BY id;

-- Q7-5-04
SELECT id, payload #>> '{filters,price_max}' AS price_max
FROM app_events
WHERE event_type = 'search'
ORDER BY id;

-- Q7-5-05
SELECT s.product_id, p.name
FROM product_specs AS s
JOIN products AS p ON p.id = s.product_id
WHERE s.specs @> '{"wireless": true}'
ORDER BY s.product_id;

-- Q7-5-06
SELECT product_id, specs -> 'battery' AS battery
FROM product_specs
WHERE specs ? 'battery'
ORDER BY product_id;

-- Q7-5-07
SELECT product_id, specs -> 'colors' AS colors
FROM product_specs
WHERE specs -> 'colors' ? '白'
ORDER BY product_id;

-- Q7-5-07 誤答: トップレベルで調べる
SELECT product_id
FROM product_specs
WHERE specs ? '白';

-- Q7-5-08
SELECT id, event_type, payload
FROM app_events
WHERE NOT payload ? 'customer_id'
ORDER BY id;

-- Q7-5-09
SELECT jsonb_typeof(specs -> 'wireless') AS wireless,
       jsonb_typeof(specs -> 'dpi')      AS dpi,
       jsonb_typeof(specs -> 'buttons')  AS buttons,
       jsonb_typeof(specs -> 'colors')   AS colors
FROM product_specs
WHERE product_id = 7;

-- Q7-5-10
SELECT s.product_id, p.name, (s.specs ->> 'pages')::integer AS ページ数
FROM product_specs AS s
JOIN products AS p ON p.id = s.product_id
WHERE (s.specs ->> 'pages')::integer >= 300
ORDER BY ページ数 DESC;

-- Q7-5-11 誤答
SELECT product_id, specs ->> 'volume_ml' AS volume_ml
FROM product_specs
WHERE specs ->> 'volume_ml' >= '1000';

-- Q7-5-11
SELECT product_id, (specs ->> 'volume_ml')::integer AS volume_ml
FROM product_specs
WHERE (specs ->> 'volume_ml')::integer >= 1000;

-- Q7-5-12
SELECT product_id,
       CASE WHEN NOT specs ? 'dpi' THEN '項目なし'
            WHEN jsonb_typeof(specs -> 'dpi') = 'null' THEN '未公表'
            ELSE specs ->> 'dpi'
       END AS "dpi の状態"
FROM product_specs
WHERE product_id BETWEEN 5 AND 8
ORDER BY product_id;

-- Q7-5-13
SELECT c.color, count(*) AS 商品数
FROM product_specs AS s,
     jsonb_array_elements_text(s.specs -> 'colors') AS c (color)
GROUP BY c.color
ORDER BY 商品数 DESC, c.color;

-- Q7-5-14
SELECT event_type,
       count(*) AS 件数,
       count(*) FILTER (WHERE payload ? 'customer_id') AS ログインあり
FROM app_events
GROUP BY event_type
ORDER BY 件数 DESC, event_type;

-- Q7-5-15
SELECT payload ->> 'keyword' AS keyword,
       count(*) AS 回数,
       round(avg((payload ->> 'results')::integer), 1) AS 平均件数
FROM app_events
WHERE event_type = 'search'
GROUP BY payload ->> 'keyword'
ORDER BY 回数 DESC, keyword;

-- Q7-5-16
SELECT (payload ->> 'customer_id')::bigint AS customer_id,
       jsonb_agg((payload -> 'product_id') ORDER BY occurred_at) AS 追加した商品
FROM app_events
WHERE event_type = 'add_to_cart'
GROUP BY (payload ->> 'customer_id')::bigint
ORDER BY customer_id;

-- Q7-5-17
SELECT jsonb_build_object('id', id, 'name', name, 'price', price) AS 商品
FROM products
WHERE category_id = 9
ORDER BY id;

-- Q7-5-18
BEGIN;
UPDATE product_specs
SET specs = (specs || '{"keys": 109, "weight_g": 980}') - 'switch'
WHERE product_id = 1
RETURNING old.specs AS 変更前, new.specs AS 変更後;
ROLLBACK;

-- Q7-5-19 items を表にする
SELECT (e.payload ->> 'order_id')::bigint AS order_id,
       (i.item ->> 'product_id')::bigint  AS product_id,
       (i.item ->> 'quantity')::integer   AS quantity,
       (i.item ->> 'unit_price')::integer AS unit_price
FROM app_events AS e,
     jsonb_array_elements(e.payload -> 'items') AS i (item)
WHERE e.event_type = 'purchase'
ORDER BY order_id, product_id;

-- Q7-5-19 order_items と突き合わせる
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

-- Q7-5-20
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

-- Q7-5-21
SELECT f.key AS フィルタ, count(*) AS 回数
FROM app_events AS e,
     jsonb_each(e.payload -> 'filters') AS f
WHERE e.event_type = 'search'
GROUP BY f.key
ORDER BY 回数 DESC, フィルタ;

-- Q7-5-22
BEGIN;
ALTER TABLE app_events ADD COLUMN customer_id bigint;
UPDATE app_events SET customer_id = (payload ->> 'customer_id')::bigint;
ALTER TABLE app_events ADD CONSTRAINT app_events_customer_id_fkey
    FOREIGN KEY (customer_id) REFERENCES customers (id);
SELECT count(*) AS 全体, count(customer_id) AS 顧客あり FROM app_events;
ROLLBACK;
