-- 1-4 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase1\1-4_order_by\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q1-4-01
SELECT id, name, price FROM products ORDER BY price DESC;

-- Q1-4-02
SELECT id, name, registered_at FROM customers ORDER BY registered_at;

-- Q1-4-03
SELECT id, name, prefecture FROM customers ORDER BY prefecture, name;

-- Q1-4-04
SELECT id, name, price FROM products ORDER BY price DESC LIMIT 5;
-- 別解: FETCH FIRST（標準 SQL）
SELECT id, name, price FROM products ORDER BY price DESC FETCH FIRST 5 ROWS ONLY;

-- Q1-4-05
SELECT name, price * 1.1 AS 税込価格 FROM products ORDER BY 税込価格 DESC;
-- 誤答: 別名を式の中で使う（エラーになる）
SELECT name, price * 1.1 AS 税込価格 FROM products ORDER BY 税込価格 * 2 DESC;

-- Q1-4-06
-- 価格の高い順の 7 件（5 位と 6 位を確かめる）
SELECT id, name, price FROM products ORDER BY price DESC LIMIT 7;
SELECT id, name, price FROM products ORDER BY price DESC, id LIMIT 5;

-- Q1-4-07
SELECT id, name, birth_date FROM customers ORDER BY birth_date;
SELECT id, name, birth_date FROM customers ORDER BY birth_date NULLS FIRST;

-- Q1-4-08
SELECT id, name, birth_date FROM customers ORDER BY birth_date DESC;
SELECT id, name, birth_date FROM customers ORDER BY birth_date DESC NULLS LAST;

-- Q1-4-09
SELECT id, name, price FROM products ORDER BY id LIMIT 10 OFFSET 10;
-- 別解: OFFSET ... FETCH（標準 SQL）
SELECT id, name, price FROM products ORDER BY id OFFSET 10 ROWS FETCH FIRST 10 ROWS ONLY;

-- Q1-4-10
-- 問題のある SQL（ORDER BY がない）
SELECT id, name, price FROM products LIMIT 5;
SELECT id, name, price FROM products ORDER BY price, id LIMIT 5;

-- Q1-4-11
SELECT id, name, price FROM products ORDER BY price DESC FETCH FIRST 5 ROWS WITH TIES;

-- Q1-4-12
SELECT id, name, price, stock, price * stock AS 在庫金額 FROM products ORDER BY 在庫金額 DESC, id LIMIT 5;
