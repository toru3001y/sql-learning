-- 4-4 INSERT / UPDATE / DELETE 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase4\4-4_dml\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q4-4-01
BEGIN;
INSERT INTO months (month) VALUES ('2026-07-01');
SELECT count(*) FROM months;
ROLLBACK;

-- Q4-4-02
BEGIN;
INSERT INTO months (month) VALUES ('2026-07-01'), ('2026-08-01'), ('2026-09-01');
SELECT month FROM months WHERE month >= '2026-06-01' ORDER BY month;
ROLLBACK;

-- Q4-4-03
BEGIN;
INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price)
VALUES (60, 2, 3, 1, 12800);
SELECT * FROM order_items WHERE order_id = 60 ORDER BY line_no;
ROLLBACK;

-- Q4-4-04 更新の前
SELECT id, stock FROM products WHERE id = 30;

-- Q4-4-04
BEGIN;
UPDATE products SET stock = 50 WHERE id = 30;
SELECT id, stock FROM products WHERE id = 30;
ROLLBACK;

-- Q4-4-05
BEGIN;
UPDATE products SET price = price + 10 WHERE id = 23;
SELECT id, name, price FROM products WHERE id = 23;
ROLLBACK;

-- Q4-4-06 削除の前に件数を確かめる
SELECT count(*) FROM order_items WHERE order_id = 60;

-- Q4-4-06
BEGIN;
DELETE FROM order_items WHERE order_id = 60;
SELECT count(*) FROM order_items WHERE order_id = 60;
ROLLBACK;

-- Q4-4-07 削除の前に件数を確かめる
SELECT count(*)
FROM order_items
WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled');

-- Q4-4-07 1. サブクエリ
BEGIN;
DELETE FROM order_items
WHERE order_id IN (SELECT id FROM orders WHERE status = 'cancelled');
SELECT count(*) FROM order_items;
ROLLBACK;

-- Q4-4-07 2. USING
BEGIN;
DELETE FROM order_items AS oi
USING orders AS o
WHERE o.id = oi.order_id
  AND o.status = 'cancelled';
SELECT count(*) FROM order_items;
ROLLBACK;

-- Q4-4-08
BEGIN;
UPDATE orders
SET status = 'shipped', shipped_at = '2026-07-01 10:00+09'
WHERE id = 60;
SELECT id, status, shipped_at FROM orders WHERE id = 60;
ROLLBACK;

-- Q4-4-09 更新の前
SELECT oi.line_no, oi.product_id, oi.unit_price, p.price
FROM order_items AS oi
JOIN products AS p ON p.id = oi.product_id
WHERE oi.order_id = 3;

-- Q4-4-09
BEGIN;
UPDATE order_items AS oi
SET unit_price = p.price
FROM products AS p
WHERE p.id = oi.product_id
  AND oi.order_id = 3;
SELECT oi.line_no, oi.product_id, oi.unit_price
FROM order_items AS oi
WHERE oi.order_id = 3;
ROLLBACK;

-- Q4-4-10
BEGIN;
CREATE TABLE work_monthly_orders (
    month  date PRIMARY KEY,
    orders integer NOT NULL
);
INSERT INTO work_monthly_orders (month, orders)
SELECT date_trunc('month', ordered_at)::date, count(*)
FROM orders
WHERE ordered_at >= '2026-01-01'
GROUP BY date_trunc('month', ordered_at)::date;
SELECT * FROM work_monthly_orders ORDER BY month;
ROLLBACK;

-- Q4-4-11
BEGIN;
UPDATE products SET price = 200;
SELECT count(*) AS 商品数, count(DISTINCT price) AS 価格の種類, min(price), max(price) FROM products;
ROLLBACK;

-- Q4-4-12
BEGIN;
DELETE FROM order_items WHERE order_id = 60;
DELETE FROM orders WHERE id = 60;
SELECT count(*) AS 注文, (SELECT count(*) FROM order_items) AS 明細 FROM orders;
ROLLBACK;

-- Q4-4-13 削除の前に件数を確かめる
SELECT (SELECT count(*) FROM order_items
        WHERE order_id IN (SELECT id FROM orders WHERE customer_id = 16)) AS 明細,
       (SELECT count(*) FROM orders WHERE customer_id = 16) AS 注文,
       (SELECT count(*) FROM customers WHERE referrer_id = 16) AS 紹介した顧客;

-- Q4-4-13
BEGIN;
DELETE FROM order_items
WHERE order_id IN (SELECT id FROM orders WHERE customer_id = 16);
DELETE FROM orders WHERE customer_id = 16;
DELETE FROM customers WHERE id = 16;
SELECT count(*) FROM customers;
ROLLBACK;

-- Q4-4-14 エラーになる例
BEGIN;
UPDATE products AS p
SET stock = p.stock - t.数量
FROM (SELECT oi.product_id, sum(oi.quantity) AS 数量
      FROM order_items AS oi
      JOIN orders AS o ON o.id = oi.order_id
      WHERE o.status = 'pending'
      GROUP BY oi.product_id) AS t
WHERE t.product_id = p.id;
ROLLBACK;

-- Q4-4-14
BEGIN;
UPDATE products AS p
SET stock = CASE WHEN p.stock >= t.数量 THEN p.stock - t.数量 ELSE 0 END
FROM (SELECT oi.product_id, sum(oi.quantity) AS 数量
      FROM order_items AS oi
      JOIN orders AS o ON o.id = oi.order_id
      WHERE o.status = 'pending'
      GROUP BY oi.product_id) AS t
WHERE t.product_id = p.id;
SELECT id, stock FROM products WHERE id IN (2, 3, 7, 11, 25) ORDER BY id;
ROLLBACK;

-- Q4-4-15 商品ごとに結合される明細の行数
SELECT oi.product_id,
       count(*) AS 結合される明細,
       count(DISTINCT oi.unit_price) AS 単価の種類
FROM products AS p
JOIN order_items AS oi ON oi.product_id = p.id
GROUP BY oi.product_id
HAVING count(DISTINCT oi.unit_price) > 1
ORDER BY oi.product_id;
