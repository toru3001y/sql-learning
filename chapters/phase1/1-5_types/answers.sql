-- 1-5 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase1\1-5_types\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q1-5-01
SELECT 7 / 2 AS 整数どうし, 7.0 / 2 AS 小数を含む;

-- Q1-5-02
SELECT CAST('2025-10-01' AS date) AS cast_の書き方, '2025-10-01'::date AS コロン2つの書き方;

-- Q1-5-03
SELECT pg_typeof(price) AS price, pg_typeof(price * 1.1) AS 税込, pg_typeof(name) AS name, pg_typeof(released_on) AS released_on, pg_typeof(discontinued_at) AS discontinued_at FROM products LIMIT 1;

-- Q1-5-04
SELECT id, stock, stock / 3 AS 整数の割り算, stock::numeric / 3 AS numericの割り算 FROM products WHERE id IN (4, 5, 8);
-- 誤答: 切り捨てた後で numeric に変換しても戻らない
SELECT id, stock, (stock / 3)::numeric AS 割った後に変換 FROM products WHERE id IN (4, 5, 8);

-- Q1-5-05
SELECT name, price || '円' AS 表示価格 FROM products;

-- Q1-5-06
SELECT id, ordered_at, ordered_at::date AS 注文日 FROM orders WHERE id IN (25, 43);

-- Q1-5-07
SELECT '2024-02-29'::date AS うるう年;
-- 存在しない日付（エラーになる）
SELECT '2025-02-30'::date;

-- Q1-5-08
-- 数字以外を含む文字列（エラーになる）
SELECT '123abc'::integer;
SELECT id, name, price FROM products WHERE price = '1000';
-- カンマを含む文字列（エラーになる）
SELECT id, name, price FROM products WHERE price = '1,000';

-- Q1-5-09
SELECT id, name, price, price * 1.08 AS 税込_8パーセント, (price * 1.08)::integer AS integerに変換 FROM products WHERE category_id = 9;
-- ちょうど .5 の場合
SELECT 2.5::integer AS 正の0_5, (-2.5)::integer AS 負の0_5, 2.4::integer AS 端数0_4;

-- Q1-5-10
SELECT id, name, stock, (100.0 / NULLIF(stock, 0))::numeric(5, 2) AS 割合 FROM products WHERE id BETWEEN 1 AND 5;

-- Q1-5-11
SELECT '2025-10-01 00:15+00'::timestamp AS timestampに変換, '2025-10-01 00:15+00'::timestamptz AS timestamptzに変換;

-- Q1-5-12
-- 意図と違う: 文字列として比べている
SELECT id, name, price FROM products WHERE price::text < '5000';
-- 文字列と数値の比べ方の違い
SELECT '24800' < '5000' AS 文字列として比べる, 24800 < 5000 AS 数値として比べる;
SELECT id, name, price FROM products WHERE price < 5000;
