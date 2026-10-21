-- 1-1 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase1\1-1_select\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q1-1-01
SELECT name, email FROM customers;

-- Q1-1-02
SELECT * FROM products;
SELECT id, name, price FROM products;

-- Q1-1-03
SELECT name AS 商品名, price AS 価格 FROM products;

-- Q1-1-04
SELECT name, price, price * 1.1 AS 税込価格 FROM products;

-- Q1-1-05
SELECT name, price, stock, price * stock AS 在庫金額 FROM products;

-- Q1-1-06
SELECT id, status, ordered_at FROM orders;

-- Q1-1-07
SELECT name || ' <' || email || '>' AS 宛先 FROM customers;
-- 誤答: 文字列をダブルクォートで囲む（エラーになる）
SELECT name || " <" || email || ">" AS 宛先 FROM customers;

-- Q1-1-08
-- 別名なし（列名が ?column? になる）
SELECT name, price * 1.1, price * stock FROM products;
-- 直した SQL
SELECT name, price * 1.1 AS 税込価格, price * stock AS 在庫金額 FROM products;

-- Q1-1-09
SELECT name AS "Product Name", price AS "Unit Price" FROM products;
-- 誤答: 空白を含む別名をダブルクォートで囲まない（エラーになる）
SELECT name AS Product Name, price AS Unit Price FROM products;
-- 誤答: 大文字の別名をダブルクォートで囲まない（列名が小文字になる）
SELECT price AS UnitPrice FROM products;

-- Q1-1-10
SELECT price AS 税抜価格, name AS 商品名, price * 1.1 AS 税込価格, price AS 比較用価格 FROM products;

-- Q1-1-11
SELECT id, name, price, stock FROM products;

-- Q1-1-12
SELECT 1 + 1;
SELECT 'PostgreSQL ' || 18 AS 文字列;
SELECT 2 + 3 * 4 AS 計算, (2 + 3) * 4 AS 括弧あり;
