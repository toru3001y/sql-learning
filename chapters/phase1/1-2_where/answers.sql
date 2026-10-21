-- 1-2 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase1\1-2_where\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q1-2-01
SELECT id, name, prefecture FROM customers WHERE prefecture = '東京都';

-- Q1-2-02
SELECT id, name, price FROM products WHERE price >= 10000;

-- Q1-2-03
SELECT id, customer_id, status, ordered_at FROM orders WHERE status = 'cancelled';

-- Q1-2-04
SELECT id, name, price FROM products WHERE price BETWEEN 1000 AND 5000;
-- 別解: 比較演算子で書く
SELECT id, name, price FROM products WHERE price >= 1000 AND price <= 5000;

-- Q1-2-05
SELECT id, name, prefecture FROM customers WHERE prefecture IN ('東京都', '大阪府');
-- 別解: OR で書く
SELECT id, name, prefecture FROM customers WHERE prefecture = '東京都' OR prefecture = '大阪府';

-- Q1-2-06
SELECT id, name FROM products WHERE name LIKE 'USB%';

-- Q1-2-07
SELECT id, status FROM orders WHERE status <> 'delivered';
-- 別解: NOT で否定する
SELECT id, status FROM orders WHERE NOT status = 'delivered';

-- Q1-2-08
-- 括弧なし（意図と違う）
SELECT id, name, prefecture, birth_date FROM customers
WHERE prefecture = '東京都' OR prefecture = '大阪府' AND birth_date >= '1990-01-01';
-- 括弧あり（意図どおり）
SELECT id, name, prefecture, birth_date FROM customers
WHERE (prefecture = '東京都' OR prefecture = '大阪府') AND birth_date >= '1990-01-01';

-- Q1-2-09
-- LIKE（大文字と小文字を区別する）
SELECT id, name FROM products WHERE name LIKE '%usb%';
-- ILIKE（大文字と小文字を区別しない）
SELECT id, name FROM products WHERE name ILIKE '%usb%';

-- Q1-2-10
SELECT id, name, prefecture FROM customers WHERE prefecture NOT IN ('東京都', '大阪府', '神奈川県');
SELECT id, name, price FROM products WHERE price NOT BETWEEN 1000 AND 5000;

-- Q1-2-11
SELECT id, ordered_at FROM orders WHERE ordered_at >= '2025-10-01' AND ordered_at < '2025-11-01';
-- 誤答の問題点の確認: 10 月 31 日の昼は範囲に入らない
SELECT '2025-10-31 12:00'::timestamptz BETWEEN '2025-10-01' AND '2025-10-31' AS 範囲に入るか;

-- Q1-2-12
SELECT id, name FROM products WHERE name LIKE '%\%%';
-- 別解: ESCAPE 句
SELECT id, name FROM products WHERE name LIKE '%#%%' ESCAPE '#';

-- Q1-2-13
-- 誤答: _ をエスケープしない（全件に一致する）
SELECT id, name FROM products WHERE name LIKE '%_%';
SELECT id, name FROM products WHERE name LIKE '%\_%';
