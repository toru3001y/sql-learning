-- 3-5 EXISTS / NOT EXISTS と NOT IN 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase3\3-5_exists\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q3-5-01
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
ORDER BY c.id;

-- Q3-5-02
SELECT c.id, c.name
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
ORDER BY c.id;

-- Q3-5-03
SELECT p.id, p.name
FROM products AS p
WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id)
ORDER BY p.id;

-- Q3-5-04
SELECT c.id, c.name
FROM categories AS c
WHERE EXISTS (SELECT 1 FROM products AS p WHERE p.category_id = c.id)
ORDER BY c.id;

-- Q3-5-05
SELECT st.name
FROM stores AS st
WHERE EXISTS (SELECT 1 FROM sales AS s WHERE s.store = st.name)
ORDER BY st.id;

-- Q3-5-06
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o
              WHERE o.customer_id = c.id AND o.status = 'cancelled')
ORDER BY c.id;

-- Q3-5-07
SELECT c.id, c.name
FROM categories AS c
WHERE EXISTS (SELECT 1 FROM categories AS ch WHERE ch.parent_id = c.id)
ORDER BY c.id;

-- Q3-5-08
SELECT r.id, r.name
FROM customers AS r
WHERE EXISTS (SELECT 1 FROM customers AS c WHERE c.referrer_id = r.id)
ORDER BY r.id;

-- Q3-5-09 1. NOT EXISTS
SELECT p.id, p.name
FROM products AS p
WHERE NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id)
ORDER BY p.id;

-- Q3-5-09 2. NOT IN
SELECT p.id, p.name
FROM products AS p
WHERE p.id NOT IN (SELECT oi.product_id FROM order_items AS oi)
ORDER BY p.id;

-- Q3-5-09 3. LEFT JOIN と IS NULL
SELECT p.id, p.name
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
WHERE oi.order_id IS NULL
ORDER BY p.id;

-- Q3-5-10 誤答
SELECT id, name
FROM customers
WHERE id NOT IN (SELECT referrer_id FROM customers);

-- Q3-5-10 サブクエリの中身を確かめる
SELECT count(*) AS 行数, count(referrer_id) AS "NULLでない行数"
FROM customers;

-- Q3-5-11 1. NOT IN のまま直す
SELECT id, name
FROM customers
WHERE id NOT IN (SELECT referrer_id FROM customers WHERE referrer_id IS NOT NULL)
ORDER BY id;

-- Q3-5-11 2. NOT EXISTS
SELECT r.id, r.name
FROM customers AS r
WHERE NOT EXISTS (SELECT 1 FROM customers AS c WHERE c.referrer_id = r.id)
ORDER BY r.id;

-- Q3-5-12
SELECT c.id, c.name
FROM customers AS c
WHERE NOT EXISTS (SELECT 1 FROM orders AS o
                  WHERE o.customer_id = c.id AND o.ordered_at >= '2026-01-01')
ORDER BY c.id;

-- Q3-5-13
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
  AND NOT EXISTS (SELECT 1 FROM orders AS o
                  WHERE o.customer_id = c.id AND o.status <> 'cancelled')
ORDER BY c.id;

-- Q3-5-14 JOIN
SELECT count(*) AS 行数
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.id
WHERE o.status = 'cancelled';

-- Q3-5-14 EXISTS
SELECT count(*) AS 行数
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o
              WHERE o.customer_id = c.id AND o.status = 'cancelled');

-- Q3-5-15 誤答
SELECT id, name, referrer_id
FROM customers
WHERE referrer_id NOT IN (1, 2)
ORDER BY id;

-- Q3-5-15
SELECT id, name, referrer_id
FROM customers
WHERE referrer_id NOT IN (1, 2) OR referrer_id IS NULL
ORDER BY id;

-- Q3-5-15 別解: IS DISTINCT FROM
SELECT id, name, referrer_id
FROM customers
WHERE referrer_id IS DISTINCT FROM 1 AND referrer_id IS DISTINCT FROM 2
ORDER BY id;

-- Q3-5-16 SELECT NULL
SELECT count(*)
FROM customers AS c
WHERE EXISTS (SELECT NULL FROM orders AS o WHERE o.customer_id = c.id);

-- Q3-5-16 SELECT 1
SELECT count(*)
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id);

-- Q3-5-17
SELECT st.name
FROM stores AS st
WHERE NOT EXISTS (SELECT 1
                  FROM sales AS c
                  WHERE NOT EXISTS (SELECT 1
                                    FROM sales AS s
                                    WHERE s.store = st.name
                                      AND s.category = c.category))
ORDER BY st.id;

-- Q3-5-17 別解: 分類の種類の数で比べる
SELECT s.store
FROM sales AS s
JOIN stores AS st ON st.name = s.store
GROUP BY s.store
HAVING count(DISTINCT s.category) = (SELECT count(DISTINCT category) FROM sales)
ORDER BY s.store;

-- Q3-5-18
SELECT c.name
FROM categories AS c
WHERE EXISTS (SELECT 1
              FROM products AS p
              WHERE p.category_id = c.id
                AND NOT EXISTS (SELECT 1 FROM order_items AS oi WHERE oi.product_id = p.id))
ORDER BY c.id;

-- Q3-5-19
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1 FROM orders AS o WHERE o.customer_id = c.id)
  AND NOT EXISTS (SELECT 1 FROM orders AS o
                  WHERE o.customer_id = c.id AND o.status <> 'delivered')
ORDER BY c.id;

-- Q3-5-20
SELECT c.id, c.name
FROM customers AS c
WHERE EXISTS (SELECT 1
              FROM orders AS o
              JOIN order_items AS oi ON oi.order_id = o.id
              JOIN products AS p ON p.id = oi.product_id
              WHERE o.customer_id = c.id AND p.category_id = 3)
  AND EXISTS (SELECT 1
              FROM orders AS o
              JOIN order_items AS oi ON oi.order_id = o.id
              JOIN products AS p ON p.id = oi.product_id
              WHERE o.customer_id = c.id AND p.category_id = 4)
ORDER BY c.id;

-- Q3-5-20 別解: グループ化して判定する
SELECT o.customer_id
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE p.category_id IN (3, 4)
GROUP BY o.customer_id
HAVING count(DISTINCT p.category_id) = 2
ORDER BY o.customer_id;
