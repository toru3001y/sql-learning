-- 1-6 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase1\1-6_functions\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q1-6-01
SELECT email, lower(email) AS 小文字 FROM customers;

-- Q1-6-02
SELECT name, length(name) AS 文字数 FROM products;

-- Q1-6-03
SELECT name, split_part(email, '@', 2) AS ドメイン FROM customers;

-- Q1-6-04
SELECT name, price, round(price * 1.1) AS 税込価格 FROM products;
-- 補足: 8% の税込価格を 3 通りに端数処理する
SELECT name, price * 1.08 AS 税込, round(price * 1.08) AS 四捨五入, trunc(price * 1.08) AS 切り捨て, ceil(price * 1.08) AS 切り上げ FROM products WHERE category_id = 9;

-- Q1-6-05
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初 FROM orders WHERE ordered_at >= '2026-06-01';

-- Q1-6-06
SELECT name, EXTRACT(year FROM birth_date) AS 生まれ年 FROM customers;

-- Q1-6-07
SELECT id, name, email FROM customers WHERE lower(email) LIKE '%@example.jp';
-- 別解: split_part でドメインを取り出して比べる
SELECT id, name, email FROM customers WHERE lower(split_part(email, '@', 2)) = 'example.jp';

-- Q1-6-08
SELECT id, ordered_at, shipped_at, shipped_at - ordered_at AS 出荷までの時間 FROM orders WHERE id BETWEEN 44 AND 50;

-- Q1-6-09
SELECT id, name, birth_date, age(date '2026-09-25', birth_date) AS 経過, EXTRACT(year FROM age(date '2026-09-25', birth_date)) AS 満年齢 FROM customers WHERE id IN (1, 5, 7, 11);

-- Q1-6-10
SELECT id, to_char(ordered_at, 'YYYY-MM') AS 注文月 FROM orders WHERE ordered_at >= '2026-06-01';
SELECT name, to_char(price, 'FM999,999') || '円' AS 表示価格 FROM products;
-- 補足: パターンの桁数が足りない場合
SELECT to_char(1234567, 'FM999,999') AS 桁が足りない, to_char(1234567, 'FM9,999,999') AS 桁が足りる;

-- Q1-6-11
SELECT id, name || '（紹介者 id: ' || referrer_id || '）' AS 連結演算子, concat(name, '（紹介者 id: ', referrer_id, '）') AS concat関数 FROM customers WHERE id IN (1, 2);
-- 補足: COALESCE と組み合わせる
SELECT id, name || '（紹介者 id: ' || COALESCE(referrer_id::text, 'なし') || '）' AS 表示 FROM customers WHERE id IN (1, 2);

-- Q1-6-12
SELECT id, ordered_at, to_char(ordered_at, 'YYYY-MM') AS 注文月_日本時間, to_char(ordered_at AT TIME ZONE 'UTC', 'YYYY-MM') AS "注文月_UTC" FROM orders WHERE to_char(ordered_at, 'YYYY-MM') <> to_char(ordered_at AT TIME ZONE 'UTC', 'YYYY-MM');
-- 別解: AT TIME ZONE で両方を timestamp にしてから比べる
SELECT id, ordered_at, date_trunc('month', ordered_at AT TIME ZONE 'Asia/Tokyo') AS 月初_日本時間, date_trunc('month', ordered_at AT TIME ZONE 'UTC') AS "月初_UTC" FROM orders WHERE date_trunc('month', ordered_at AT TIME ZONE 'Asia/Tokyo') <> date_trunc('month', ordered_at AT TIME ZONE 'UTC');
-- 誤答: 月初の「時刻」どうしを比べてしまう（全件が返る）
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初_日本時間, date_trunc('month', ordered_at, 'UTC') AS "月初_UTC" FROM orders WHERE date_trunc('month', ordered_at) <> date_trunc('month', ordered_at, 'UTC') ORDER BY id LIMIT 3;

-- Q1-6-13
SET TimeZone = 'UTC';
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初 FROM orders WHERE id IN (25, 43);
RESET TimeZone;
SHOW TimeZone;
SELECT id, ordered_at, date_trunc('month', ordered_at) AS 月初 FROM orders WHERE id IN (25, 43);
