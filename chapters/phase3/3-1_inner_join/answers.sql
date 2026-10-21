-- 3-1 INNER JOIN 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase3\3-1_inner_join\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q3-1-01
SELECT oi.line_no, p.name, oi.quantity
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 3
ORDER BY oi.line_no;

-- Q3-1-02
SELECT o.id, o.ordered_at, c.name
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE o.id BETWEEN 1 AND 10
ORDER BY o.id;

-- Q3-1-03
SELECT p.name, p.price, c.name AS カテゴリ名
FROM products AS p
JOIN categories AS c ON c.id = p.category_id
ORDER BY p.id;

-- Q3-1-04
SELECT s.id, s.store, s.item, st.prefecture
FROM sales AS s
JOIN stores AS st ON st.name = s.store
WHERE s.id BETWEEN 1 AND 10;

-- Q3-1-05 テーブル名で書いた場合
SELECT order_items.line_no, products.name, order_items.quantity
FROM order_items
JOIN products ON products.id = order_items.product_id
WHERE order_items.order_id = 3
ORDER BY order_items.line_no;

-- Q3-1-06
SELECT p.name, oi.quantity, oi.unit_price, oi.quantity * oi.unit_price AS 金額
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 5
ORDER BY oi.line_no;

-- Q3-1-07
SELECT o.id, o.ordered_at, o.status, p.name, oi.quantity
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
WHERE o.customer_id = 1
ORDER BY o.id, oi.line_no;

-- Q3-1-08
SELECT p.name, p.price
FROM products AS p
JOIN categories AS c ON c.id = p.category_id
WHERE c.name = '技術書';

-- Q3-1-09
SELECT o.id, c.name, o.ordered_at
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE c.prefecture = '大阪府'
ORDER BY o.id;

-- Q3-1-10
SELECT st.name, count(*) AS 件数
FROM stores AS st
JOIN sales AS s ON s.store = st.name
GROUP BY st.name
ORDER BY st.name;

-- Q3-1-11
SELECT o.id, c.name, sum(oi.quantity * oi.unit_price) AS 合計金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.id, c.name
ORDER BY o.id
LIMIT 10;

-- Q3-1-11 別解: 主キーでグループ化する
SELECT o.id, c.name, sum(oi.quantity * oi.unit_price) AS 合計金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.id, c.id
ORDER BY o.id
LIMIT 10;

-- Q3-1-12
SELECT c.id, c.name, sum(oi.quantity * oi.unit_price) AS 購入金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.id
ORDER BY 購入金額 DESC;

-- Q3-1-13
SELECT c.name AS カテゴリ名,
       sum(oi.quantity) AS 販売数量,
       sum(oi.quantity * oi.unit_price) AS 販売金額
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
JOIN categories AS c ON c.id = p.category_id
GROUP BY c.name
ORDER BY 販売金額 DESC;

-- Q3-1-14
SELECT oi.order_id, p.name, oi.unit_price AS 注文時の単価, p.price AS 現在の価格,
       p.price - oi.unit_price AS 差額
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.unit_price <> p.price
ORDER BY oi.order_id, oi.line_no;

-- Q3-1-15
SELECT p.name, p.price, r.label AS 価格帯
FROM products AS p
JOIN price_ranges AS r ON p.price BETWEEN r.min_price AND r.max_price
ORDER BY p.price;

-- Q3-1-16
SELECT r.label, count(*) AS 商品数
FROM price_ranges AS r
JOIN products AS p ON p.price BETWEEN r.min_price AND r.max_price
GROUP BY r.id
ORDER BY r.id;

-- Q3-1-17 誤答
SELECT id, name, ordered_at
FROM orders
JOIN customers ON customers.id = orders.customer_id
WHERE customer_id = 2;

-- Q3-1-17
SELECT o.id, c.name, o.ordered_at
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE o.customer_id = 2;

-- Q3-1-18 誤答1
SELECT oi.order_id, p.name
FROM order_items AS oi
JOIN products AS p USING (product_id);

-- Q3-1-18 誤答2
SELECT o.id, c.name
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE orders.id = 1;

-- Q3-1-19
SELECT c.prefecture, sum(oi.quantity * oi.unit_price) AS 購入金額
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.prefecture
ORDER BY 購入金額 DESC;

-- Q3-1-20
SELECT st.prefecture, sum(s.quantity * s.unit_price) AS 売上金額
FROM sales AS s
JOIN stores AS st ON st.name = s.store
GROUP BY st.prefecture
ORDER BY st.prefecture;

-- Q3-1-21 誤答
SELECT o.customer_id, count(*) AS 注文回数
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.customer_id
ORDER BY o.customer_id;

-- Q3-1-21
SELECT o.customer_id, count(DISTINCT o.id) AS 注文回数
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
GROUP BY o.customer_id
ORDER BY o.customer_id;

-- Q3-1-22 誤答
SELECT p.category_id, sum(p.stock) AS 在庫数, sum(oi.quantity) AS 販売数量
FROM products AS p
JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY p.category_id
ORDER BY p.category_id;

-- Q3-1-22 商品だけで在庫数を合計する
SELECT category_id, sum(stock) AS 在庫数
FROM products
GROUP BY category_id
ORDER BY category_id;

-- Q3-1-23
SELECT date_trunc('month', o.ordered_at)::date AS 月,
       c.name AS カテゴリ名,
       sum(oi.quantity * oi.unit_price) AS 販売金額
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.id
JOIN products AS p ON p.id = oi.product_id
JOIN categories AS c ON c.id = p.category_id
WHERE o.status <> 'cancelled'
  AND o.ordered_at >= '2026-01-01'
GROUP BY 月, c.name
ORDER BY 月, c.name;

-- Q3-1-24
SELECT c.id, c.name,
       count(DISTINCT oi.product_id) AS 商品の種類,
       max(o.ordered_at) AS 最後の注文日時
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY c.id
ORDER BY c.id;

-- Q3-1-25
SELECT p.name,
       count(*) AS 件数,
       sum((p.price - oi.unit_price) * oi.quantity) AS 差額の合計
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.unit_price < p.price
GROUP BY p.id
ORDER BY p.id;
