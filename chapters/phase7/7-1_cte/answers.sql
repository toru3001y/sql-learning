-- 7-1 CTE 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase7\7-1_cte\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q7-1-01
WITH order_totals AS (
    SELECT order_id, sum(quantity * unit_price) AS 合計金額
    FROM order_items
    GROUP BY order_id
)
SELECT order_id, 合計金額
FROM order_totals
WHERE 合計金額 >= 30000
ORDER BY 合計金額 DESC;

-- Q7-1-02
WITH customer_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT c.name, t.購入金額
FROM customer_totals AS t
JOIN customers AS c ON c.id = t.customer_id
ORDER BY t.購入金額 DESC
LIMIT 5;

-- Q7-1-03
WITH monthly AS (
    SELECT date_trunc('month', ordered_at)::date AS 月, count(*) AS 件数
    FROM orders
    GROUP BY date_trunc('month', ordered_at)::date
)
SELECT 月, 件数
FROM monthly
WHERE 件数 >= 4
ORDER BY 月;

-- Q7-1-04
WITH store_sales AS (
    SELECT store, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY store
)
SELECT store, 売上金額
FROM store_sales
WHERE 売上金額 > (SELECT avg(売上金額) FROM store_sales)
ORDER BY 売上金額 DESC;

-- Q7-1-05
WITH monthly (月, 件数) AS (
    SELECT date_trunc('month', ordered_at)::date, count(*)
    FROM orders
    GROUP BY 1
)
SELECT 月, 件数
FROM monthly
WHERE 件数 >= 4
ORDER BY 月;

-- Q7-1-06
WITH sold AS (
    SELECT DISTINCT product_id FROM order_items
)
SELECT p.id, p.name
FROM products AS p
LEFT JOIN sold AS s ON s.product_id = p.id
WHERE s.product_id IS NULL
ORDER BY p.id;

-- Q7-1-07
WITH daily AS (
    SELECT sold_on, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY sold_on
)
SELECT sold_on, 売上金額
FROM daily
WHERE 売上金額 = (SELECT max(売上金額) FROM daily);

-- Q7-1-08
WITH order_counts AS (
    SELECT customer_id, count(*) AS 注文回数
    FROM orders
    GROUP BY customer_id
),
purchase_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT c.customer_id, c.注文回数, p.購入金額
FROM order_counts AS c
LEFT JOIN purchase_totals AS p ON p.customer_id = c.customer_id
ORDER BY c.customer_id;

-- Q7-1-09
WITH customer_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT customer_id, 購入金額
FROM customer_totals
WHERE 購入金額 > (SELECT avg(購入金額) FROM customer_totals)
ORDER BY 購入金額 DESC;

-- Q7-1-10
WITH product_sales AS (
    SELECT p.category_id, p.name, sum(oi.quantity) AS 販売数量
    FROM order_items AS oi
    JOIN products AS p ON p.id = oi.product_id
    GROUP BY p.id
),
category_max AS (
    SELECT category_id, max(販売数量) AS 最大
    FROM product_sales
    GROUP BY category_id
)
SELECT c.name AS カテゴリ名, s.name AS 商品名, s.販売数量
FROM product_sales AS s
JOIN category_max AS m ON m.category_id = s.category_id AND m.最大 = s.販売数量
JOIN categories AS c ON c.id = s.category_id
ORDER BY c.id;

-- Q7-1-11
WITH line_amounts AS (
    SELECT oi.order_id, oi.quantity * oi.unit_price AS 金額
    FROM order_items AS oi
),
order_totals AS (
    SELECT o.customer_id, o.id, sum(l.金額) AS 合計金額
    FROM orders AS o
    JOIN line_amounts AS l ON l.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.id
),
customer_avg AS (
    SELECT customer_id, avg(合計金額) AS 平均金額
    FROM order_totals
    GROUP BY customer_id
)
SELECT c.name, round(a.平均金額) AS 平均金額
FROM customer_avg AS a
JOIN customers AS c ON c.id = a.customer_id
ORDER BY a.平均金額 DESC
LIMIT 5;

-- Q7-1-12
WITH monthly AS (
    SELECT m.month, count(o.id) AS 件数
    FROM months AS m
    LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
    GROUP BY m.month
)
SELECT cur.month, cur.件数, prev.件数 AS 前月の件数
FROM monthly AS cur
LEFT JOIN monthly AS prev ON prev.month = (cur.month - interval '1 month')::date
ORDER BY cur.month;

-- Q7-1-13
WITH monthly AS (
    SELECT m.month, count(o.id) AS 件数
    FROM months AS m
    LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
    GROUP BY m.month
)
SELECT round(avg(件数), 2) AS 平均
FROM monthly;

-- Q7-1-14
WITH store_category AS (
    SELECT store, category, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY store, category
)
SELECT sc.store, sc.category, sc.売上金額
FROM store_category AS sc
WHERE sc.売上金額 = (SELECT max(sc2.売上金額)
                     FROM store_category AS sc2
                     WHERE sc2.store = sc.store)
ORDER BY sc.store;

-- Q7-1-15
WITH orders AS (
    SELECT * FROM public.orders WHERE status = 'cancelled'
)
SELECT count(*) FROM orders;

-- Q7-1-15 実際のテーブルの件数も求める
WITH orders AS (
    SELECT * FROM public.orders WHERE status = 'cancelled'
)
SELECT (SELECT count(*) FROM orders) AS cteの件数,
       (SELECT count(*) FROM public.orders) AS テーブルの件数;

-- Q7-1-16
WITH first_orders AS (
    SELECT customer_id, date_trunc('month', min(ordered_at))::date AS 初回の月
    FROM orders
    GROUP BY customer_id
)
SELECT 初回の月, count(*) AS 人数
FROM first_orders
GROUP BY 初回の月
ORDER BY 初回の月;

-- Q7-1-17
BEGIN;
CREATE TABLE work_deleted_items (
    order_id   bigint,
    line_no    integer,
    product_id bigint,
    quantity   integer,
    unit_price integer
);
WITH deleted AS (
    DELETE FROM order_items
    WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled')
    RETURNING order_id, line_no, product_id, quantity, unit_price
)
INSERT INTO work_deleted_items
SELECT * FROM deleted;
SELECT (SELECT count(*) FROM work_deleted_items) AS 移した件数,
       (SELECT count(*) FROM order_items) AS 残った明細;
ROLLBACK;

-- Q7-1-18
BEGIN;
WITH changed AS (
    UPDATE products SET price = round(price * 1.1)
    WHERE category_id = 9
    RETURNING old.price AS 改定前, new.price AS 改定後
)
SELECT count(*) AS 商品数, sum(改定前) AS 改定前の合計, sum(改定後) AS 改定後の合計
FROM changed;
ROLLBACK;

-- Q7-1-19 1. 外側で products を読む
BEGIN;
WITH t AS (
    UPDATE products SET price = price + 100 WHERE id = 1 RETURNING *
)
SELECT id, price FROM products WHERE id = 1;
ROLLBACK;

-- Q7-1-19 2. 外側で t を読む
BEGIN;
WITH t AS (
    UPDATE products SET price = price + 100 WHERE id = 1 RETURNING *
)
SELECT id, price FROM t;
ROLLBACK;

-- Q7-1-20
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
WITH incoming (seq, product_id, stock) AS (
    VALUES (1, 2, 25), (2, 2, 40), (3, 3, 30)
),
latest AS (
    SELECT DISTINCT ON (product_id) product_id, stock
    FROM incoming
    ORDER BY product_id, seq DESC
)
INSERT INTO work_stock (product_id, stock)
SELECT product_id, stock FROM latest
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;
