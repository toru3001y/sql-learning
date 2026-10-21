-- 2-4 句の評価順序 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase2\2-4_eval_order\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q2-4-02 誤答
SELECT item, quantity * unit_price AS 金額
FROM sales
WHERE 金額 >= 10000;

-- Q2-4-02
SELECT item, quantity * unit_price AS 金額
FROM sales
WHERE quantity * unit_price >= 10000;

-- Q2-4-03
SELECT item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 DESC
LIMIT 5;

-- Q2-4-04 誤答
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING 件数 >= 30;

-- Q2-4-04
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING count(*) >= 30;

-- Q2-4-05
SELECT to_char(sold_on, 'YYYY-MM') AS 月, count(*) AS 件数
FROM sales
GROUP BY 月
ORDER BY 月;

-- Q2-4-06
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY category
ORDER BY 数量 DESC;

-- Q2-4-06 列の番号を使った元の SQL
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY 1
ORDER BY 2 DESC;

-- Q2-4-07 誤答
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY 売上金額 / 1000;

-- Q2-4-07
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY 売上金額;

-- Q2-4-07 別解
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY sum(quantity * unit_price) / 1000;

-- Q2-4-08 誤答
SELECT customer_id, count(*) AS 注文回数
FROM orders
WHERE count(*) >= 5
GROUP BY customer_id;

-- Q2-4-08
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING count(*) >= 5;

-- Q2-4-09 誤答
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING status <> 'cancelled';

-- Q2-4-09
SELECT customer_id, count(*) AS 注文回数
FROM orders
WHERE status <> 'cancelled'
GROUP BY customer_id;

-- Q2-4-10
SELECT id, item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 DESC, id
LIMIT 3;

-- Q2-4-10 4〜6 位
SELECT id, item, quantity * unit_price AS 金額
FROM sales
ORDER BY 金額 DESC, id
LIMIT 3 OFFSET 3;

-- Q2-4-12 誤答
SELECT date_trunc('month', ordered_at) AS ordered_at, count(*) AS 件数
FROM orders
GROUP BY ordered_at
ORDER BY ordered_at;

-- Q2-4-12
SELECT date_trunc('month', ordered_at) AS 月, count(*) AS 件数
FROM orders
GROUP BY 月
ORDER BY 月;

-- Q2-4-13 誤答
SELECT id, name AS price, price AS 価格
FROM products
ORDER BY price
LIMIT 5;

-- Q2-4-13
SELECT id, name AS 商品名, price AS 価格
FROM products
ORDER BY 価格
LIMIT 5;

-- Q2-4-14 FROM と WHERE と GROUP BY
SELECT count(*) AS "FROMの後",
       count(*) FILTER (WHERE store <> 'オンライン') AS "WHEREの後",
       count(DISTINCT sold_on) FILTER (WHERE store <> 'オンライン') AS "GROUP BYの後"
FROM sales;

-- Q2-4-14 HAVING の後（LIMIT を外す）
SELECT sold_on, count(*) AS 件数
FROM sales
WHERE store <> 'オンライン'
GROUP BY sold_on
HAVING count(*) >= 2
ORDER BY 件数 DESC, sold_on;

-- Q2-4-14 元の SQL
SELECT sold_on, count(*) AS 件数
FROM sales
WHERE store <> 'オンライン'
GROUP BY sold_on
HAVING count(*) >= 2
ORDER BY 件数 DESC, sold_on
LIMIT 5;
