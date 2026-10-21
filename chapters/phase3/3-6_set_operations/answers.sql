-- 3-6 集合演算 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase3\3-6_set_operations\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q3-6-01
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
UNION
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
ORDER BY customer_id;

-- Q3-6-02
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
INTERSECT
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
ORDER BY customer_id;

-- Q3-6-03
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01'
EXCEPT
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
ORDER BY customer_id;

-- Q3-6-04 UNION
SELECT count(*) AS 行数
FROM (SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
      UNION
      SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01') AS t;

-- Q3-6-04 UNION ALL
SELECT count(*) AS 行数
FROM (SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01'
      UNION ALL
      SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01') AS t;

-- Q3-6-05
SELECT prefecture FROM stores
UNION
SELECT prefecture FROM customers
ORDER BY prefecture;

-- Q3-6-06
SELECT name FROM stores
UNION
SELECT store FROM sales;

-- Q3-6-07
SELECT *
FROM (VALUES ('cash', '現金'), ('card', 'カード'), ('qr', 'QR決済')) AS t (code, label);

-- Q3-6-07 別解: VALUES だけで書く
VALUES ('cash', '現金'), ('card', 'カード'), ('qr', 'QR決済');

-- Q3-6-08 誤答
SELECT id, name FROM customers
UNION
SELECT id FROM products;

-- Q3-6-09 誤答
SELECT id FROM customers
UNION
SELECT name FROM products;

-- Q3-6-09
SELECT id::text AS 値 FROM customers WHERE id <= 2
UNION ALL
SELECT name FROM products WHERE id <= 2;

-- Q3-6-10 誤答
SELECT customer_id FROM orders WHERE ordered_at < '2025-07-01' ORDER BY customer_id
UNION
SELECT customer_id FROM orders WHERE ordered_at >= '2026-01-01';

-- Q3-6-11
SELECT id AS 顧客id, name AS 名前 FROM customers WHERE id <= 2
UNION ALL
SELECT id, name FROM products WHERE id <= 2;

-- Q3-6-12
SELECT id FROM products
EXCEPT
SELECT product_id FROM order_items
ORDER BY id;

-- Q3-6-13
(SELECT name AS 店舗名, '店舗マスタだけ' AS ある場所 FROM stores
 EXCEPT
 SELECT store, '店舗マスタだけ' FROM sales)
UNION ALL
(SELECT store, '売上だけ' FROM sales
 EXCEPT
 SELECT name, '売上だけ' FROM stores);

-- Q3-6-14
SELECT s.id, s.payment, t.label
FROM sales AS s
JOIN (VALUES ('cash', '現金'), ('card', 'カード'), ('qr', 'QR決済')) AS t (code, label)
  ON t.code = s.payment
WHERE s.id BETWEEN 1 AND 10
ORDER BY s.id;

-- Q3-6-15
SELECT to_char(ordered_at, 'YYYY-MM') AS 月, '注文' AS 種類, count(*) AS 件数
FROM orders
WHERE ordered_at >= '2026-04-01'
GROUP BY to_char(ordered_at, 'YYYY-MM')
UNION ALL
SELECT to_char(sold_on, 'YYYY-MM'), '売上', count(*)
FROM sales
GROUP BY to_char(sold_on, 'YYYY-MM')
ORDER BY 月, 種類;

-- Q3-6-16 括弧なし
SELECT prefecture FROM stores
UNION
SELECT prefecture FROM customers WHERE id <= 5
INTERSECT
SELECT prefecture FROM customers WHERE id BETWEEN 11 AND 15
ORDER BY prefecture;

-- Q3-6-16 括弧あり
(SELECT prefecture FROM stores
 UNION
 SELECT prefecture FROM customers WHERE id <= 5)
INTERSECT
SELECT prefecture FROM customers WHERE id BETWEEN 11 AND 15
ORDER BY prefecture;

-- Q3-6-17 EXCEPT ALL
SELECT t.customer_id, count(*) AS 残った行数
FROM (SELECT customer_id FROM orders
      EXCEPT ALL
      SELECT customer_id FROM orders WHERE status = 'cancelled') AS t
GROUP BY t.customer_id
ORDER BY t.customer_id;

-- Q3-6-17 EXCEPT
SELECT t.customer_id, count(*) AS 残った行数
FROM (SELECT customer_id FROM orders
      EXCEPT
      SELECT customer_id FROM orders WHERE status = 'cancelled') AS t
GROUP BY t.customer_id
ORDER BY t.customer_id;

-- Q3-6-18
(SELECT name AS 商品名, price AS 価格, '最高' AS 区分
 FROM products
 ORDER BY price DESC
 LIMIT 1)
UNION ALL
(SELECT name, price, '最安'
 FROM products
 ORDER BY price
 LIMIT 1);

-- Q3-6-19
SELECT id FROM customers
EXCEPT
SELECT referrer_id FROM customers
ORDER BY id;

-- Q3-6-20
SELECT m.month, count(s.id) AS 売上件数
FROM (VALUES (date '2026-04-01'), (date '2026-05-01'), (date '2026-06-01')) AS m (month)
LEFT JOIN sales AS s ON s.store = '新宿店'
                    AND date_trunc('month', s.sold_on)::date = m.month
GROUP BY m.month
ORDER BY m.month;

-- Q3-6-20 型を付けない場合
SELECT m.month, count(s.id) AS 売上件数
FROM (VALUES ('2026-04-01'), ('2026-05-01'), ('2026-06-01')) AS m (month)
LEFT JOIN sales AS s ON s.store = '新宿店'
                    AND date_trunc('month', s.sold_on)::date = m.month
GROUP BY m.month
ORDER BY m.month;
