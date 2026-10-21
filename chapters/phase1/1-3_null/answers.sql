-- 1-3 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase1\1-3_null\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q1-3-01
SELECT id, name, birth_date FROM customers WHERE birth_date IS NULL;

-- Q1-3-02
SELECT id, status, ordered_at, shipped_at FROM orders WHERE shipped_at IS NOT NULL;

-- Q1-3-03
SELECT id, name, discontinued_at FROM products WHERE discontinued_at IS NULL;

-- Q1-3-04
SELECT id, name, referrer_id FROM customers WHERE referrer_id IS NULL;

-- Q1-3-05
SELECT name, COALESCE(referrer_id, 0) AS 紹介者id FROM customers;

-- Q1-3-06
-- 誤答: = NULL（0 件になる）
SELECT id, name, birth_date FROM customers WHERE birth_date = NULL;
SELECT id, name, birth_date FROM customers WHERE birth_date IS NULL;

-- Q1-3-07
SELECT count(*) AS 全件数 FROM customers;
SELECT count(*) AS 生まれ_1990年より前 FROM customers WHERE birth_date < '1990-01-01';
SELECT count(*) AS 生まれ_1990年以降 FROM customers WHERE birth_date >= '1990-01-01';
-- 補足: 未登録の件数
SELECT count(*) AS 未登録 FROM customers WHERE birth_date IS NULL;

-- Q1-3-08
-- 誤答: 在庫 0 で割ってエラーになる
SELECT name, stock, 100.0 / stock AS 割合 FROM products;
SELECT name, stock, 100.0 / NULLIF(stock, 0) AS 割合 FROM products;

-- Q1-3-09
-- 誤答: date 型と文字列を COALESCE に混ぜる（エラーになる）
SELECT name, COALESCE(birth_date, '未登録') FROM customers;
SELECT name, COALESCE(birth_date::text, '未登録') AS 誕生日 FROM customers;

-- Q1-3-10
-- 意図と違う: 紹介者のいない顧客が含まれない
SELECT id, name, referrer_id FROM customers WHERE referrer_id <> 1;

-- Q1-3-11
SELECT id, name, referrer_id FROM customers WHERE referrer_id IS DISTINCT FROM 1;
-- 別解: IS NULL を OR で加える
SELECT id, name, referrer_id FROM customers WHERE referrer_id <> 1 OR referrer_id IS NULL;

-- Q1-3-12
SELECT TRUE AND NULL AS "TRUE AND NULL", FALSE AND NULL AS "FALSE AND NULL", TRUE OR NULL AS "TRUE OR NULL", FALSE OR NULL AS "FALSE OR NULL", NOT NULL AS "NOT NULL";

-- Q1-3-13
SELECT '' IS NULL AS 空文字列はnullか, length('') AS 空文字列の長さ, length(NULL) AS nullの長さ, '商品' || '' AS 空文字列と連結, '商品' || NULL AS nullと連結;
