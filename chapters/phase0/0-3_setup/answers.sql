-- 0-3 解答（SQL で実行できる部分だけ）
-- learner で shop に接続して、標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase0\0-3_setup\answers.sql | docker compose exec -T db psql -U learner -d shop
-- Q0-3-03 はエラーになるのが正解なので、ON_ERROR_STOP は設定しない。

-- Q0-3-01
\du
\drds
SHOW TimeZone;

-- Q0-3-02
SELECT count(*) FROM customers;
SELECT count(*) FROM categories;
SELECT count(*) FROM products;
SELECT count(*) FROM orders;
SELECT count(*) FROM order_items;

-- Q0-3-02 別解（UNION ALL は 3-6 で扱う）
SELECT 'customers' AS table_name, count(*) FROM customers
UNION ALL SELECT 'categories', count(*) FROM categories
UNION ALL SELECT 'products', count(*) FROM products
UNION ALL SELECT 'orders', count(*) FROM orders
UNION ALL SELECT 'order_items', count(*) FROM order_items;

-- Q0-3-03（どちらもエラーになる）
CREATE DATABASE test_db;
CREATE ROLE test_role;

-- Q0-3-04
UPDATE customers SET name = '変更テスト' WHERE id = 1;
SELECT id, name FROM customers WHERE id = 1;
\i /sql/reset.sql
SELECT id, name FROM customers WHERE id = 1;

-- Q0-3-05
\d orders
