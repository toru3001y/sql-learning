-- 3-2 外部結合 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase3\3-2_outer_join\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q3-2-01
SELECT c.id, c.name, o.id AS 注文id, o.ordered_at
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE c.id >= 15
ORDER BY c.id, o.id;

-- Q3-2-02
SELECT c.id, c.name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.id IS NULL;

-- Q3-2-03
SELECT p.id, p.name, p.price
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
WHERE oi.order_id IS NULL;

-- Q3-2-04
SELECT c.id, c.name
FROM categories AS c
LEFT JOIN products AS p ON p.category_id = c.id
WHERE p.id IS NULL
ORDER BY c.id;

-- Q3-2-05
SELECT st.name, st.opened_on
FROM stores AS st
LEFT JOIN sales AS s ON s.store = st.name
WHERE s.id IS NULL;

-- Q3-2-06
SELECT DISTINCT s.store
FROM sales AS s
LEFT JOIN stores AS st ON st.name = s.store
WHERE st.id IS NULL;

-- Q3-2-07
SELECT c.name, count(p.id) AS 商品数
FROM categories AS c
LEFT JOIN products AS p ON p.category_id = c.id
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-08
SELECT c.id, c.name
FROM orders AS o
RIGHT JOIN customers AS c ON c.id = o.customer_id
WHERE o.id IS NULL;

-- Q3-2-09
SELECT m.month, count(o.id) AS 注文件数
FROM months AS m
LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
GROUP BY m.month
ORDER BY m.month;

-- Q3-2-10
SELECT p.id, p.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY p.id
ORDER BY p.id;

-- Q3-2-11
SELECT c.id, c.name, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-12 誤答
SELECT c.id, c.name, count(*) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-13
SELECT c.id, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id AND o.status <> 'cancelled'
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-13 WHERE に書いた場合
SELECT c.id, count(o.id) AS 注文件数
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.status <> 'cancelled'
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-14
SELECT st.name AS 店舗マスタ, s.store AS 売上の店舗, count(s.id) AS 売上件数
FROM stores AS st
FULL JOIN sales AS s ON s.store = st.name
GROUP BY st.name, s.store
ORDER BY st.name, s.store;

-- Q3-2-15
SELECT st.name, st.prefecture, COALESCE(sum(s.quantity * s.unit_price), 0) AS 売上金額
FROM stores AS st
LEFT JOIN sales AS s ON s.store = st.name
GROUP BY st.id
ORDER BY st.id;

-- Q3-2-16
SELECT c.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM categories AS c
LEFT JOIN products AS p ON p.category_id = c.id
LEFT JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-17
SELECT c.id, c.name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id AND o.ordered_at >= '2026-01-01'
WHERE o.id IS NULL
ORDER BY c.id;

-- Q3-2-17 誤答: 日付の条件を WHERE に書く
SELECT c.id, c.name
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
WHERE o.ordered_at >= '2026-01-01' AND o.id IS NULL
ORDER BY c.id;

-- Q3-2-18
SELECT c.id, c.name,
       CASE WHEN max(o.ordered_at) IS NULL THEN '注文なし'
            ELSE max(o.ordered_at)::text
       END AS 最後の注文
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-19
SELECT p.name, count(oi.order_id) AS 販売回数
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY p.id
ORDER BY 販売回数 DESC, p.id;

-- Q3-2-20
SELECT p.id, p.name, max(o.ordered_at) AS 最後に売れた日時
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
LEFT JOIN orders AS o ON o.id = oi.order_id
GROUP BY p.id
ORDER BY p.id;

-- Q3-2-21 誤答
SELECT c.id, o.id AS 注文id, oi.line_no, oi.product_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE c.id >= 16
ORDER BY c.id, o.id, oi.line_no;

-- Q3-2-21
SELECT c.id, o.id AS 注文id, oi.line_no, oi.product_id
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
LEFT JOIN order_items AS oi ON oi.order_id = o.id
WHERE c.id >= 16
ORDER BY c.id, o.id, oi.line_no;

-- Q3-2-22
SELECT p.id, p.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM products AS p
LEFT JOIN (order_items AS oi
           JOIN orders AS o ON o.id = oi.order_id AND o.status <> 'cancelled')
       ON oi.product_id = p.id
GROUP BY p.id
ORDER BY p.id;

-- Q3-2-22 別解: FILTER で除く
SELECT p.id, p.name,
       COALESCE(sum(oi.quantity) FILTER (WHERE o.status <> 'cancelled'), 0) AS 販売数量
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
LEFT JOIN orders AS o ON o.id = oi.order_id
GROUP BY p.id
ORDER BY p.id;

-- Q3-2-22 誤答: WHERE でキャンセルを除く
SELECT p.id, p.name, COALESCE(sum(oi.quantity), 0) AS 販売数量
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.id
LEFT JOIN orders AS o ON o.id = oi.order_id
WHERE o.status <> 'cancelled'
GROUP BY p.id
ORDER BY p.id;

-- Q3-2-23
SELECT m.month,
       count(DISTINCT o.id) AS 注文件数,
       COALESCE(sum(oi.quantity * oi.unit_price), 0) AS 合計金額
FROM months AS m
LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
LEFT JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY m.month
ORDER BY m.month;

-- Q3-2-24
SELECT c.id, c.name,
       count(o.id) AS 注文件数,
       count(o.id) FILTER (WHERE o.status = 'cancelled') AS キャンセル件数,
       CASE WHEN count(o.id) = 0 THEN '注文なし'
            WHEN count(o.id) = count(o.id) FILTER (WHERE o.status = 'cancelled') THEN 'キャンセルのみ'
            ELSE '購入あり'
       END AS 区分
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.id
GROUP BY c.id
ORDER BY c.id;

-- Q3-2-25
SELECT DISTINCT COALESCE(st.name, s.store) AS 店舗名,
       CASE WHEN s.id IS NULL THEN '店舗マスタだけ' ELSE '売上だけ' END AS ある場所
FROM stores AS st
FULL JOIN sales AS s ON s.store = st.name
WHERE st.id IS NULL OR s.id IS NULL;
