-- 2-1 集約関数と NULL の扱い 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase2\2-1_aggregate\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q2-1-01
SELECT count(*) AS 行数
FROM sales;

-- Q2-1-02
SELECT sum(quantity) AS 数量の合計
FROM sales;

-- Q2-1-03
SELECT sum(quantity * unit_price) AS 売上金額の合計
FROM sales;

-- Q2-1-04
SELECT max(unit_price) AS 最高単価,
       min(unit_price) AS 最低単価
FROM sales;

-- Q2-1-05
SELECT min(sold_on) AS 最初の売上日,
       max(sold_on) AS 最後の売上日
FROM sales;

-- Q2-1-06
SELECT count(*) AS 全体の行数,
       count(staff) AS 担当者がいる行数
FROM sales;

-- Q2-1-07
SELECT count(discount) AS 記録あり,
       count(*) - count(discount) AS 記録なし
FROM sales;

-- Q2-1-07 別解
SELECT count(discount) AS 記録あり,
       count(*) FILTER (WHERE discount IS NULL) AS 記録なし
FROM sales;

-- Q2-1-07 誤答
SELECT count(discount IS NULL) AS 記録なし
FROM sales;

-- Q2-1-08
SELECT max(price) AS 最高値,
       min(price) AS 最低値,
       avg(price) AS 平均値
FROM products;

-- Q2-1-09
SELECT sum(stock) AS 在庫数の合計
FROM products;

-- Q2-1-10
SELECT count(*) AS 件数,
       count(birth_date) AS 誕生日の登録あり
FROM customers;

-- Q2-1-11
SELECT count(*) AS 行数,
       sum(quantity) AS 数量の合計,
       sum(quantity * unit_price) AS 金額の合計
FROM order_items;

-- Q2-1-12
SELECT count(*) AS 件数,
       sum(quantity * unit_price) AS 売上金額の合計
FROM sales
WHERE store = '梅田店';

-- Q2-1-13
SELECT avg(discount) AS 平均1,
       avg(COALESCE(discount, 0)) AS 平均2
FROM sales;

-- Q2-1-14
SELECT count(*) AS 全体,
       count(*) FILTER (WHERE store = '渋谷店') AS 渋谷店,
       count(*) FILTER (WHERE store = '梅田店') AS 梅田店,
       count(*) FILTER (WHERE store = '博多店') AS 博多店,
       count(*) FILTER (WHERE store = 'オンライン') AS オンライン
FROM sales;

-- Q2-1-15
SELECT count(*) AS 全体,
       count(CASE WHEN store = '渋谷店' THEN 1 END) AS 渋谷店,
       count(CASE WHEN store = '梅田店' THEN 1 END) AS 梅田店,
       count(CASE WHEN store = '博多店' THEN 1 END) AS 博多店,
       count(CASE WHEN store = 'オンライン' THEN 1 END) AS オンライン
FROM sales;

-- Q2-1-15 別解
SELECT count(*) AS 全体,
       sum(CASE WHEN store = '渋谷店' THEN 1 ELSE 0 END) AS 渋谷店,
       sum(CASE WHEN store = '梅田店' THEN 1 ELSE 0 END) AS 梅田店,
       sum(CASE WHEN store = '博多店' THEN 1 ELSE 0 END) AS 博多店,
       sum(CASE WHEN store = 'オンライン' THEN 1 ELSE 0 END) AS オンライン
FROM sales;

-- Q2-1-15 誤答
SELECT count(CASE WHEN store = '渋谷店' THEN 1 ELSE 0 END) AS 渋谷店
FROM sales;

-- Q2-1-16
SELECT sum(quantity * unit_price) FILTER (WHERE payment = 'cash') AS 現金,
       sum(quantity * unit_price) FILTER (WHERE payment = 'card') AS カード,
       sum(quantity * unit_price) FILTER (WHERE payment = 'qr') AS "QR"
FROM sales;

-- Q2-1-16 別解
SELECT sum(CASE WHEN payment = 'cash' THEN quantity * unit_price END) AS 現金,
       sum(CASE WHEN payment = 'card' THEN quantity * unit_price END) AS カード,
       sum(CASE WHEN payment = 'qr' THEN quantity * unit_price END) AS "QR"
FROM sales;

-- Q2-1-17
SELECT count(*) AS 件数, sum(quantity) AS 数量の合計, max(unit_price) AS 最高単価
FROM sales
WHERE store = '新宿店';

-- Q2-1-17 直した SQL
SELECT count(*) AS 件数, COALESCE(sum(quantity), 0) AS 数量の合計, max(unit_price) AS 最高単価
FROM sales
WHERE store = '新宿店';

-- Q2-1-18
SELECT COALESCE(sum(quantity), 0) AS 販売数量の合計
FROM order_items
WHERE product_id = 15;

-- Q2-1-18 誤答
SELECT sum(COALESCE(quantity, 0)) AS 販売数量の合計
FROM order_items
WHERE product_id = 15;

-- Q2-1-19
SELECT avg(unit_price) AS 平均単価,
       round(avg(unit_price)) AS 平均単価_整数
FROM sales;

-- Q2-1-20
SELECT sum(quantity * unit_price - discount) AS 値引き後の合計
FROM sales;

-- Q2-1-20 正しい合計
SELECT sum(quantity * unit_price - COALESCE(discount, 0)) AS 値引き後の合計
FROM sales;

-- Q2-1-20 別解
SELECT sum(quantity * unit_price) - COALESCE(sum(discount), 0) AS 値引き後の合計
FROM sales;

-- Q2-1-21
SELECT count(*) AS 全体,
       count(*) FILTER (WHERE status = 'pending') AS pending,
       count(*) FILTER (WHERE status = 'shipped') AS shipped,
       count(*) FILTER (WHERE status = 'delivered') AS delivered,
       count(*) FILTER (WHERE status = 'cancelled') AS cancelled
FROM orders;

-- Q2-1-22
SELECT avg(stock) AS 平均1,
       avg(NULLIF(stock, 0)) AS 平均2
FROM products;

-- Q2-1-23
SELECT sum(stock) / count(*) AS 平均1, avg(stock) AS 平均2
FROM products;

-- Q2-1-23 同じ値を求める
SELECT sum(stock)::numeric / count(*) AS 平均
FROM products;

-- Q2-1-23 別解
SELECT sum(stock) / count(*)::numeric AS 平均
FROM products;

-- Q2-1-24
SELECT store, sum(quantity * unit_price) AS 売上金額の合計
FROM sales;

-- Q2-1-25 誤答
SELECT name, max(price) FROM products;

-- Q2-1-25
SELECT name, price
FROM products
ORDER BY price DESC
LIMIT 1;

-- Q2-1-26
SELECT count(*) AS 全体,
       count(*) FILTER (WHERE discount > 0) AS 値引きあり,
       count(*) FILTER (WHERE discount = 0) AS 値引き0,
       count(*) FILTER (WHERE discount IS NULL) AS 記録なし,
       round(avg(discount) FILTER (WHERE discount > 0)) AS 値引きありの平均
FROM sales;

-- Q2-1-26 誤答
SELECT round(avg(discount)) FILTER (WHERE discount > 0) AS 値引きありの平均
FROM sales;
