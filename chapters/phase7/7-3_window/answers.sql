-- 7-3 ウィンドウ関数 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase7\7-3_window\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q7-3-01
SELECT name, price,
       row_number() OVER (ORDER BY price DESC) AS 番号
FROM products
ORDER BY 番号;

-- Q7-3-02
SELECT name, price,
       round(avg(price) OVER ()) AS 全体の平均
FROM products
ORDER BY price DESC
LIMIT 5;

-- Q7-3-03
SELECT category_id, name, price,
       round(avg(price) OVER (PARTITION BY category_id)) AS カテゴリの平均
FROM products
ORDER BY category_id, price;

-- Q7-3-04
SELECT store, id,
       row_number() OVER (PARTITION BY store ORDER BY id) AS 店舗内の番号
FROM sales
WHERE id <= 20
ORDER BY store, id;

-- Q7-3-05
SELECT category_id, name, price,
       max(price) OVER (PARTITION BY category_id) AS カテゴリの最高価格
FROM products
ORDER BY category_id, price DESC;

-- Q7-3-06
SELECT id, ordered_at,
       lag(ordered_at) OVER (ORDER BY ordered_at) AS 前回の注文日時
FROM orders
WHERE customer_id = 17
ORDER BY ordered_at;

-- Q7-3-07
SELECT id, ordered_at,
       lead(ordered_at) OVER (ORDER BY ordered_at) AS 次の注文日時
FROM orders
WHERE customer_id = 17
ORDER BY ordered_at;

-- Q7-3-08
SELECT id, name, count(*) OVER () AS 全体の人数
FROM customers
ORDER BY id
LIMIT 5;

-- Q7-3-09
SELECT name, price,
       rank() OVER (ORDER BY price DESC) AS 順位
FROM products
ORDER BY 順位, name
LIMIT 8;

-- Q7-3-10
WITH counted AS (
    SELECT id, store, count(*) OVER (PARTITION BY store) AS 店舗の件数
    FROM sales
)
SELECT id, store, 店舗の件数
FROM counted
WHERE id <= 10
ORDER BY id;

-- Q7-3-10 誤答: WHERE で絞ってから数える
SELECT id, store, count(*) OVER (PARTITION BY store) AS 店舗の件数
FROM sales
WHERE id <= 10
ORDER BY id;

-- Q7-3-11
SELECT name, price,
       row_number() OVER (ORDER BY price DESC) AS row_number,
       rank()       OVER (ORDER BY price DESC) AS rank,
       dense_rank() OVER (ORDER BY price DESC) AS dense_rank
FROM products
WHERE price BETWEEN 1000 AND 3000
ORDER BY price DESC, name;

-- Q7-3-12
WITH product_sales AS (
    SELECT p.category_id, p.name, sum(oi.quantity) AS 販売数量
    FROM order_items AS oi
    JOIN products AS p ON p.id = oi.product_id
    GROUP BY p.id
),
ranked AS (
    SELECT category_id, name, 販売数量,
           rank() OVER (PARTITION BY category_id ORDER BY 販売数量 DESC) AS 順位
    FROM product_sales
)
SELECT category_id, name, 販売数量
FROM ranked
WHERE 順位 = 1
ORDER BY category_id;

-- Q7-3-13 誤答
SELECT name, price, rank() OVER (ORDER BY price DESC) AS 順位
FROM products
WHERE 順位 <= 5;

-- Q7-3-13
WITH ranked AS (
    SELECT name, price, rank() OVER (ORDER BY price DESC) AS 順位
    FROM products
)
SELECT name, price, 順位
FROM ranked
WHERE 順位 <= 5
ORDER BY 順位, name;

-- Q7-3-14
WITH daily AS (
    SELECT sold_on, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY sold_on
)
SELECT sold_on, 売上金額,
       sum(売上金額) OVER (ORDER BY sold_on) AS 累計
FROM daily
ORDER BY sold_on
LIMIT 10;

-- Q7-3-15
WITH daily AS (
    SELECT sold_on, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY sold_on
)
SELECT sold_on, 売上金額,
       round(avg(売上金額) OVER (ORDER BY sold_on ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)) AS 移動平均
FROM daily
ORDER BY sold_on
LIMIT 10;

-- Q7-3-16
SELECT customer_id, id, ordered_at::date AS 注文日,
       ordered_at::date - lag(ordered_at::date) OVER (PARTITION BY customer_id ORDER BY ordered_at) AS 前回からの日数
FROM orders
WHERE status <> 'cancelled'
  AND customer_id IN (1, 2)
ORDER BY customer_id, ordered_at;

-- Q7-3-17
WITH monthly AS (
    SELECT m.month, count(o.id) AS 件数
    FROM months AS m
    LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
    GROUP BY m.month
)
SELECT month, 件数,
       lag(件数) OVER (ORDER BY month) AS 前月,
       件数 - lag(件数) OVER (ORDER BY month) AS 増減
FROM monthly
ORDER BY month;

-- Q7-3-18
SELECT store, sum(quantity * unit_price) AS 売上金額,
       round(sum(quantity * unit_price) * 100.0 / sum(sum(quantity * unit_price)) OVER (), 1) AS 割合
FROM sales
GROUP BY store
ORDER BY 売上金額 DESC;

-- Q7-3-19
WITH customer_totals AS (
    SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id
)
SELECT customer_id, 購入金額,
       ntile(4) OVER (ORDER BY 購入金額 DESC) AS グループ
FROM customer_totals
ORDER BY 購入金額 DESC;

-- Q7-3-20
SELECT category_id, name, price,
       rank() OVER w AS 順位,
       max(price) OVER w - price AS 最高価格との差
FROM products
WINDOW w AS (PARTITION BY category_id ORDER BY price DESC)
ORDER BY category_id, 順位;

-- Q7-3-21 誤答
SELECT sold_on, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER (ORDER BY sold_on) AS 累計
FROM sales
WHERE sold_on <= '2026-04-03'
ORDER BY sold_on, id;

-- Q7-3-21 1. id も並べ替えのキーにする
SELECT sold_on, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER (ORDER BY sold_on, id) AS 累計
FROM sales
WHERE sold_on <= '2026-04-03'
ORDER BY sold_on, id;

-- Q7-3-21 2. ROWS で指定する
SELECT sold_on, id, quantity * unit_price AS 金額,
       sum(quantity * unit_price) OVER (ORDER BY sold_on, id
                                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS 累計
FROM sales
WHERE sold_on <= '2026-04-03'
ORDER BY sold_on, id;

-- Q7-3-22 誤答
SELECT name, price,
       first_value(name) OVER (ORDER BY price) AS 最安,
       last_value(name) OVER (ORDER BY price) AS 最高
FROM products
WHERE category_id = 9
ORDER BY price;

-- Q7-3-22
SELECT name, price,
       first_value(name) OVER w AS 最安,
       last_value(name) OVER w AS 最高
FROM products
WHERE category_id = 9
WINDOW w AS (ORDER BY price ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING)
ORDER BY price;

-- Q7-3-23
WITH item_sales AS (
    SELECT store, item, sum(quantity * unit_price) AS 売上金額
    FROM sales
    GROUP BY store, item
),
ranked AS (
    SELECT store, item, 売上金額,
           rank() OVER (PARTITION BY store ORDER BY 売上金額 DESC) AS 順位
    FROM item_sales
)
SELECT store, 順位, item, 売上金額
FROM ranked
WHERE 順位 <= 3
ORDER BY store, 順位, item;

-- Q7-3-24
WITH days AS (
    SELECT DISTINCT sold_on
    FROM sales
    WHERE store = '渋谷店'
),
gaps AS (
    SELECT lag(sold_on) OVER (ORDER BY sold_on) AS 前の売上日,
           sold_on AS 売上日,
           sold_on - lag(sold_on) OVER (ORDER BY sold_on) AS 間隔
    FROM days
)
SELECT 前の売上日, 売上日, 間隔
FROM gaps
WHERE 間隔 = (SELECT max(間隔) FROM gaps);

-- Q7-3-25
WITH numbered AS (
    SELECT customer_id, id, ordered_at,
           row_number() OVER (PARTITION BY customer_id ORDER BY ordered_at, id) AS 回
    FROM orders
),
first_two AS (
    SELECT customer_id,
           max(ordered_at) FILTER (WHERE 回 = 1) AS 初回,
           max(ordered_at) FILTER (WHERE 回 = 2) AS 二回目
    FROM numbered
    WHERE 回 <= 2
    GROUP BY customer_id
)
SELECT customer_id, 初回, 二回目, 二回目::date - 初回::date AS 日数
FROM first_two
WHERE 二回目 IS NOT NULL
ORDER BY customer_id;
