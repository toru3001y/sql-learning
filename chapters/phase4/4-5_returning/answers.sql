-- 4-5 RETURNING 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase4\4-5_returning\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q4-5-01
BEGIN;
CREATE TABLE work_members (
    id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text
);
INSERT INTO work_members (name) VALUES ('山田')
RETURNING id;
ROLLBACK;

-- Q4-5-02
BEGIN;
CREATE TABLE work_members (
    id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name text
);
INSERT INTO work_members (name) VALUES ('山田'), ('鈴木'), ('佐藤')
RETURNING id, name;
ROLLBACK;

-- Q4-5-03
BEGIN;
UPDATE products SET price = price + 10 WHERE id = 23
RETURNING id, name, price;
ROLLBACK;

-- Q4-5-04
BEGIN;
DELETE FROM order_items WHERE order_id = 60
RETURNING *;
ROLLBACK;

-- Q4-5-05
BEGIN;
UPDATE products SET price = 100 WHERE id = 999
RETURNING id, price;
ROLLBACK;

-- Q4-5-06
BEGIN;
UPDATE products SET price = round(price * 1.1)
WHERE category_id = 9
RETURNING name, old.price AS 改定前, new.price AS 改定後, new.price - old.price AS 差額;
ROLLBACK;

-- Q4-5-07
BEGIN;
DELETE FROM order_items WHERE order_id = 60
RETURNING order_id, line_no, old.quantity AS old_quantity, new.quantity AS new_quantity;
ROLLBACK;

-- Q4-5-08
BEGIN;
INSERT INTO months (month) VALUES ('2026-07-01')
RETURNING old.month AS old_month, new.month AS new_month;
ROLLBACK;

-- Q4-5-09
BEGIN;
UPDATE products SET price = round(price * 1.1)
WHERE category_id = 9
RETURNING WITH (OLD AS 前, NEW AS 後)
          name, 前.price AS 改定前, 後.price AS 改定後, 後.price - 前.price AS 差額;
ROLLBACK;

-- Q4-5-10
BEGIN;
UPDATE products SET stock = stock - 3 WHERE id = 7
RETURNING name, stock,
          CASE WHEN stock < 5 THEN '要発注' ELSE '十分' END AS 状態;
ROLLBACK;

-- Q4-5-11
BEGIN;
CREATE TABLE work_monthly_orders (month date PRIMARY KEY, orders integer NOT NULL);
INSERT INTO work_monthly_orders (month, orders)
SELECT date_trunc('month', ordered_at)::date, count(*)
FROM orders
WHERE ordered_at >= '2026-01-01'
GROUP BY date_trunc('month', ordered_at)::date
RETURNING month, orders, CASE WHEN orders >= 5 THEN '5件以上' END AS 印;
ROLLBACK;

-- Q4-5-12 商品 7（在庫 5）から 2 個
BEGIN;
UPDATE products SET stock = stock - 2
WHERE id = 7 AND stock >= 2
RETURNING id, old.stock AS 変更前, new.stock AS 変更後;
ROLLBACK;

-- Q4-5-12 商品 3（在庫 0）から 2 個
BEGIN;
UPDATE products SET stock = stock - 2
WHERE id = 3 AND stock >= 2
RETURNING id, old.stock AS 変更前, new.stock AS 変更後;
ROLLBACK;
