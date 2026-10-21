-- 3-3 自己結合と CROSS JOIN 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase3\3-3_self_cross_join\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q3-3-01
SELECT c.name AS 顧客名, r.name AS 紹介者名
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
ORDER BY c.id;

-- Q3-3-02
SELECT c.id, c.name AS 顧客名, r.name AS 紹介者名
FROM customers AS c
LEFT JOIN customers AS r ON r.id = c.referrer_id
ORDER BY c.id;

-- Q3-3-03
SELECT c.name AS カテゴリ名, p.name AS 親カテゴリ名
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
ORDER BY c.id;

-- Q3-3-04
SELECT c.id, c.name
FROM categories AS c
JOIN categories AS p ON p.id = c.parent_id
WHERE p.name = '食品';

-- Q3-3-05
SELECT st.name, m.month
FROM stores AS st
CROSS JOIN months AS m
WHERE m.month BETWEEN '2026-04-01' AND '2026-06-01'
ORDER BY st.id, m.month;

-- Q3-3-06
SELECT count(*) AS 行数
FROM stores
CROSS JOIN price_ranges;

-- Q3-3-06 カンマで書いた場合
SELECT count(*) AS 行数
FROM stores, price_ranges;

-- Q3-3-07 誤答
SELECT customers.name, customers.name
FROM customers
JOIN customers ON customers.id = customers.referrer_id;

-- Q3-3-08
SELECT c.name AS 顧客名, c.prefecture AS 顧客の都道府県,
       r.name AS 紹介者名, r.prefecture AS 紹介者の都道府県
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
ORDER BY c.id;

-- Q3-3-09
SELECT r.id, r.name, count(c.id) AS 紹介した人数
FROM customers AS r
LEFT JOIN customers AS c ON c.referrer_id = r.id
GROUP BY r.id
ORDER BY r.id;

-- Q3-3-10
SELECT c.name AS 顧客名, r.name AS 紹介者名, c.prefecture
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
WHERE c.prefecture = r.prefecture
ORDER BY c.id;

-- Q3-3-11
SELECT c.name AS カテゴリ名, g.name AS 親の親
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
LEFT JOIN categories AS g ON g.id = p.parent_id
ORDER BY c.id;

-- Q3-3-12
SELECT a.name AS 顧客1, b.name AS 顧客2
FROM customers AS a
JOIN customers AS b ON b.prefecture = a.prefecture AND a.id < b.id
WHERE a.prefecture = '東京都'
ORDER BY a.id, b.id;

-- Q3-3-12 行数の比較
SELECT count(*) FILTER (WHERE a.id < b.id) AS "a.id < b.id",
       count(*) FILTER (WHERE a.id <> b.id) AS "a.id <> b.id",
       count(*) AS 条件なし
FROM customers AS a
JOIN customers AS b ON b.prefecture = a.prefecture
WHERE a.prefecture = '東京都';

-- Q3-3-13
SELECT a.name AS 商品1, b.name AS 商品2, a.price
FROM products AS a
JOIN products AS b ON b.price = a.price AND a.id < b.id
ORDER BY a.price, a.id;

-- Q3-3-14
SELECT st.name, m.month, count(s.id) AS 売上件数
FROM stores AS st
CROSS JOIN months AS m
LEFT JOIN sales AS s ON s.store = st.name
                   AND date_trunc('month', s.sold_on)::date = m.month
WHERE m.month >= '2026-04-01'
GROUP BY st.name, m.month
ORDER BY st.name, m.month;

-- Q3-3-15
SELECT c.name AS 顧客名, r.name AS 紹介者名, rr.name AS 紹介者の紹介者名
FROM customers AS c
JOIN customers AS r ON r.id = c.referrer_id
JOIN customers AS rr ON rr.id = r.referrer_id
ORDER BY c.id;

-- Q3-3-16 誤答
SELECT count(*)
FROM orders, customers;

-- Q3-3-16
SELECT count(*)
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id;

-- Q3-3-16 ON を書き忘れた場合
SELECT count(*)
FROM orders AS o
JOIN customers AS c;

-- Q3-3-17
SELECT r.name AS 紹介者名, sum(oi.quantity * oi.unit_price) AS 購入金額
FROM customers AS r
JOIN customers AS c ON c.referrer_id = r.id
JOIN orders AS o ON o.customer_id = c.id
JOIN order_items AS oi ON oi.order_id = o.id
WHERE o.status <> 'cancelled'
GROUP BY r.id
ORDER BY 購入金額 DESC;

-- Q3-3-18
SELECT a.customer_id, a.id AS 前の注文, b.id AS 後の注文,
       b.ordered_at::date - a.ordered_at::date AS 日数
FROM orders AS a
JOIN orders AS b ON b.customer_id = a.customer_id
                AND b.ordered_at > a.ordered_at
                AND b.ordered_at <= a.ordered_at + interval '70 days'
ORDER BY a.customer_id, a.id, b.id;

-- Q3-3-19
SELECT c.id,
       CASE WHEN g.id IS NOT NULL THEN g.name || ' > ' || p.name || ' > ' || c.name
            WHEN p.id IS NOT NULL THEN p.name || ' > ' || c.name
            ELSE c.name
       END AS 階層
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
LEFT JOIN categories AS g ON g.id = p.parent_id
ORDER BY c.id;

-- Q3-3-19 別解: concat
SELECT c.id,
       concat(g.name || ' > ', p.name || ' > ', c.name) AS 階層
FROM categories AS c
LEFT JOIN categories AS p ON p.id = c.parent_id
LEFT JOIN categories AS g ON g.id = p.parent_id
ORDER BY c.id;

-- Q3-3-20
SELECT a.product_id AS 商品1のid, pa.name AS 商品1,
       b.product_id AS 商品2のid, pb.name AS 商品2,
       count(*) AS 回数
FROM order_items AS a
JOIN order_items AS b ON b.order_id = a.order_id AND a.product_id < b.product_id
JOIN products AS pa ON pa.id = a.product_id
JOIN products AS pb ON pb.id = b.product_id
GROUP BY a.product_id, pa.name, b.product_id, pb.name
ORDER BY 回数 DESC, a.product_id, b.product_id
LIMIT 5;

-- Q3-3-20 同じ注文に同じ商品が 2 行ないかを確かめる
SELECT order_id, product_id, count(*)
FROM order_items
GROUP BY order_id, product_id
HAVING count(*) > 1;
