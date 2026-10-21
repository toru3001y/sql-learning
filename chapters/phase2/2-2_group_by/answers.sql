-- 2-2 GROUP BY / HAVING 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase2\2-2_group_by\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q2-2-01
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store;

-- Q2-2-02
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY sum(quantity * unit_price) DESC;

-- Q2-2-02 別解
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store
ORDER BY 売上金額 DESC;

-- Q2-2-03
SELECT category, sum(quantity) AS 数量
FROM sales
GROUP BY category;

-- Q2-2-04
SELECT payment, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY payment;

-- Q2-2-05
SELECT item, sum(quantity) AS 数量
FROM sales
GROUP BY item
ORDER BY sum(quantity) DESC;

-- Q2-2-06
SELECT sold_on, count(*) AS 件数
FROM sales
GROUP BY sold_on
ORDER BY sold_on;

-- Q2-2-07
SELECT prefecture, count(*) AS 顧客数
FROM customers
GROUP BY prefecture
ORDER BY count(*) DESC, prefecture;

-- Q2-2-08
SELECT status, count(*) AS 件数
FROM orders
GROUP BY status;

-- Q2-2-09
SELECT category_id, count(*) AS 商品数, round(avg(price)) AS 平均価格
FROM products
GROUP BY category_id
ORDER BY category_id;

-- Q2-2-10
SELECT order_id, count(*) AS 明細の行数, sum(quantity * unit_price) AS 合計金額
FROM order_items
GROUP BY order_id
ORDER BY order_id
LIMIT 10;

-- Q2-2-11
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING count(*) >= 30;

-- Q2-2-12
SELECT customer_id, count(*) AS 注文回数
FROM orders
GROUP BY customer_id
HAVING count(*) >= 3
ORDER BY count(*) DESC, customer_id;

-- Q2-2-13
SELECT store, category, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY store, category
ORDER BY store, category;

-- Q2-2-14
SELECT date_trunc('month', sold_on) AS 月, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY date_trunc('month', sold_on)
ORDER BY date_trunc('month', sold_on);

-- Q2-2-14 別解
SELECT to_char(sold_on, 'YYYY-MM') AS 月, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
GROUP BY to_char(sold_on, 'YYYY-MM')
ORDER BY to_char(sold_on, 'YYYY-MM');

-- Q2-2-15
SELECT date_trunc('month', ordered_at) AS 月, count(*) AS 注文件数
FROM orders
GROUP BY date_trunc('month', ordered_at)
ORDER BY date_trunc('month', ordered_at);

-- Q2-2-16
SELECT staff, count(*) AS 件数, sum(quantity * unit_price) AS 売上金額
FROM sales
WHERE staff IS NOT NULL
GROUP BY staff
ORDER BY sum(quantity * unit_price) DESC;

-- Q2-2-17
SELECT referrer_id, count(*) AS 紹介した人数
FROM customers
WHERE referrer_id IS NOT NULL
GROUP BY referrer_id
ORDER BY referrer_id;

-- Q2-2-17 除かなかった場合
SELECT referrer_id, count(*) AS 紹介した人数
FROM customers
GROUP BY referrer_id
ORDER BY referrer_id;

-- Q2-2-18
SELECT store, sum(quantity * unit_price) AS 売上金額
FROM sales
WHERE category IN ('食品', '飲料')
GROUP BY store
HAVING sum(quantity * unit_price) >= 10000;

-- Q2-2-19
SELECT customer_id, count(*) AS 注文回数
FROM orders
WHERE status <> 'cancelled'
GROUP BY customer_id
HAVING count(*) >= 4
ORDER BY customer_id;

-- Q2-2-19 別解
SELECT customer_id, count(*) FILTER (WHERE status <> 'cancelled') AS 注文回数
FROM orders
GROUP BY customer_id
HAVING count(*) FILTER (WHERE status <> 'cancelled') >= 4
ORDER BY customer_id;

-- Q2-2-20
SELECT order_id, sum(quantity * unit_price) AS 合計金額
FROM order_items
GROUP BY order_id
HAVING sum(quantity * unit_price) >= 30000
ORDER BY sum(quantity * unit_price) DESC;

-- Q2-2-21
SELECT product_id, sum(quantity) AS 販売数量
FROM order_items
GROUP BY product_id
ORDER BY sum(quantity) DESC
LIMIT 5;

-- Q2-2-21 確認
SELECT product_id, sum(quantity) AS 販売数量
FROM order_items
GROUP BY product_id
HAVING sum(quantity) = 11;

-- Q2-2-21 直した SQL
SELECT product_id, sum(quantity) AS 販売数量
FROM order_items
GROUP BY product_id
ORDER BY sum(quantity) DESC, product_id
LIMIT 5;

-- Q2-2-22 誤答1
SELECT store, payment, count(*) AS 件数
FROM sales
GROUP BY store;

-- Q2-2-22 直した SQL 1
SELECT store, payment, count(*) AS 件数
FROM sales
GROUP BY store, payment
ORDER BY store, payment;

-- Q2-2-22 誤答2
SELECT store, count(*) AS 件数
FROM sales
WHERE count(*) >= 30
GROUP BY store;

-- Q2-2-23
SELECT prefecture, string_agg(name, '、' ORDER BY id) AS 顧客
FROM customers
GROUP BY prefecture;

-- Q2-2-24
SELECT CASE EXTRACT(isodow FROM sold_on)
           WHEN 1 THEN '月' WHEN 2 THEN '火' WHEN 3 THEN '水' WHEN 4 THEN '木'
           WHEN 5 THEN '金' WHEN 6 THEN '土' WHEN 7 THEN '日'
       END AS 曜日,
       count(*) AS 件数
FROM sales
GROUP BY EXTRACT(isodow FROM sold_on)
ORDER BY EXTRACT(isodow FROM sold_on);

-- Q2-2-24 別解
SELECT to_char(sold_on, 'ID') AS 番号, count(*) AS 件数
FROM sales
GROUP BY to_char(sold_on, 'ID')
ORDER BY to_char(sold_on, 'ID');

-- Q2-2-25
SELECT store,
       count(*) AS 件数,
       sum(quantity * unit_price) AS 売上金額,
       sum(quantity * unit_price - COALESCE(discount, 0)) AS 値引き後の売上金額,
       count(*) FILTER (WHERE discount > 0) AS 値引きあり,
       round(avg(quantity * unit_price)) AS 平均売上金額
FROM sales
GROUP BY store
ORDER BY store;

-- Q2-2-26
SELECT store,
       count(*) FILTER (WHERE payment = 'cash') AS cash,
       count(*) FILTER (WHERE payment = 'card') AS card,
       count(*) FILTER (WHERE payment = 'qr') AS qr
FROM sales
GROUP BY store
ORDER BY store;

-- Q2-2-27
SELECT to_char(sold_on, 'YYYY-MM') AS 月,
       sum(quantity * unit_price) FILTER (WHERE store = '渋谷店') AS 渋谷店,
       sum(quantity * unit_price) FILTER (WHERE store = '梅田店') AS 梅田店,
       sum(quantity * unit_price) FILTER (WHERE store = '博多店') AS 博多店,
       sum(quantity * unit_price) FILTER (WHERE store = 'オンライン') AS オンライン
FROM sales
GROUP BY to_char(sold_on, 'YYYY-MM')
ORDER BY to_char(sold_on, 'YYYY-MM');

-- Q2-2-28 HAVING
SELECT store, count(*) AS 件数
FROM sales
GROUP BY store
HAVING store <> 'オンライン';

-- Q2-2-28 WHERE
SELECT store, count(*) AS 件数
FROM sales
WHERE store <> 'オンライン'
GROUP BY store;
