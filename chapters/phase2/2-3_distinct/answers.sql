-- 2-3 DISTINCT 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase2\2-3_distinct\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q2-3-01
SELECT DISTINCT prefecture
FROM customers;

-- Q2-3-01 別解
SELECT prefecture
FROM customers
GROUP BY prefecture;

-- Q2-3-02
SELECT DISTINCT customer_id
FROM orders
ORDER BY customer_id;

-- Q2-3-03
SELECT count(DISTINCT product_id) AS 商品の種類
FROM order_items;

-- Q2-3-04
SELECT DISTINCT store, category
FROM sales
ORDER BY store, category;

-- Q2-3-05
SELECT count(DISTINCT sold_on) AS 売上のあった日数
FROM sales;

-- Q2-3-06
SELECT DISTINCT EXTRACT(year FROM birth_date) AS 誕生年
FROM customers
ORDER BY 誕生年;

-- Q2-3-06 種類の数
SELECT count(DISTINCT EXTRACT(year FROM birth_date)) AS 誕生年の種類
FROM customers;

-- Q2-3-07
SELECT store,
       count(DISTINCT item) AS 品名の種類,
       count(DISTINCT staff) AS 担当者の人数
FROM sales
GROUP BY store
ORDER BY store;

-- Q2-3-08
SELECT DISTINCT customer_id, status
FROM orders
ORDER BY customer_id, status;

-- Q2-3-08 GROUP BY
SELECT customer_id, status
FROM orders
GROUP BY customer_id, status
ORDER BY customer_id, status;

-- Q2-3-09
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at, status
FROM orders
ORDER BY customer_id, ordered_at DESC;

-- Q2-3-10
SELECT DISTINCT ON (category_id) category_id, name, price
FROM products
ORDER BY category_id, price;

-- Q2-3-10 誤答
SELECT category_id, name, min(price)
FROM products
GROUP BY category_id;

-- Q2-3-11
SELECT store, string_agg(DISTINCT staff, '、' ORDER BY staff) AS 担当者
FROM sales
GROUP BY store
ORDER BY store;

-- Q2-3-12 誤答
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at
FROM orders
ORDER BY ordered_at DESC;

-- Q2-3-13 誤答
SELECT DISTINCT prefecture
FROM customers
ORDER BY registered_at;

-- Q2-3-14 顧客 12 の注文
SELECT id, ordered_at, status
FROM orders
WHERE customer_id = 12
ORDER BY ordered_at;

-- Q2-3-14
SELECT DISTINCT ON (customer_id) customer_id, id, ordered_at, status
FROM orders
ORDER BY customer_id, ordered_at DESC, id DESC;

-- Q2-3-15 括弧あり
SELECT DISTINCT (customer_id), status
FROM orders
ORDER BY customer_id, status;

-- Q2-3-15 括弧なし
SELECT DISTINCT customer_id, status
FROM orders
ORDER BY customer_id, status;
