-- 3-4 サブクエリ 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase3\3-4_subquery\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q3-4-01
SELECT name, price
FROM products
WHERE price > (SELECT avg(price) FROM products);

-- Q3-4-01 誤答: WHERE に集約関数を書く
SELECT name, price
FROM products
WHERE price > avg(price);

-- Q3-4-02
SELECT name, price
FROM products
WHERE price = (SELECT max(price) FROM products);

-- Q3-4-03
SELECT name, price
FROM products
WHERE price = (SELECT min(price) FROM products);

-- Q3-4-04
SELECT id, name
FROM customers
WHERE id IN (SELECT customer_id FROM orders)
ORDER BY id;

-- Q3-4-05
SELECT name, price
FROM products
WHERE category_id IN (SELECT id FROM categories WHERE name = '技術書');

-- Q3-4-06
SELECT name, price,
       round(price - (SELECT avg(price) FROM products)) AS 平均との差
FROM products
WHERE category_id = 9;

-- Q3-4-07
SELECT count(*) AS 件数
FROM sales
WHERE store = '渋谷店'
  AND unit_price > (SELECT avg(unit_price) FROM sales WHERE store = '渋谷店');

-- Q3-4-08
SELECT max(t.合計金額) AS 最大, min(t.合計金額) AS 最小, round(avg(t.合計金額)) AS 平均
FROM (SELECT order_id, sum(quantity * unit_price) AS 合計金額
      FROM order_items
      GROUP BY order_id) AS t;

-- Q3-4-09
SELECT id, customer_id, ordered_at
FROM orders
WHERE ordered_at = (SELECT max(ordered_at) FROM orders);

-- Q3-4-10
SELECT max(t.注文件数) AS 最大の件数
FROM (SELECT customer_id, count(*) AS 注文件数
      FROM orders
      GROUP BY customer_id) AS t;

-- Q3-4-11
SELECT p.category_id, p.name, p.price
FROM products AS p
WHERE p.price = (SELECT min(p2.price)
                 FROM products AS p2
                 WHERE p2.category_id = p.category_id)
ORDER BY p.category_id;

-- Q3-4-11 別解: FROM 句のサブクエリと結合する
SELECT p.category_id, p.name, p.price
FROM products AS p
JOIN (SELECT category_id, min(price) AS 最安値
      FROM products
      GROUP BY category_id) AS m
  ON m.category_id = p.category_id AND m.最安値 = p.price
ORDER BY p.category_id;

-- Q3-4-12
SELECT customer_id, id, ordered_at
FROM orders
WHERE (customer_id, ordered_at) IN (SELECT customer_id, max(ordered_at)
                                    FROM orders
                                    GROUP BY customer_id)
ORDER BY customer_id, id;

-- Q3-4-13
SELECT p.category_id, p.name, p.price
FROM products AS p
WHERE p.price > (SELECT avg(p2.price)
                 FROM products AS p2
                 WHERE p2.category_id = p.category_id)
ORDER BY p.category_id, p.price;

-- Q3-4-14
SELECT c.id, c.name,
       (SELECT count(*)
        FROM orders AS o
        WHERE o.customer_id = c.id AND o.status <> 'cancelled') AS 注文件数
FROM customers AS c
ORDER BY c.id;

-- Q3-4-15 誤答
SELECT name,
       (SELECT ordered_at FROM orders WHERE customer_id = 1) AS 注文日時
FROM customers
WHERE id = 1;

-- Q3-4-15
SELECT name,
       (SELECT max(ordered_at) FROM orders WHERE customer_id = 1) AS 注文日時
FROM customers
WHERE id = 1;

-- Q3-4-16 誤答
SELECT id, name
FROM customers
WHERE id IN (SELECT customer_id, status FROM orders WHERE status = 'cancelled');

-- Q3-4-17
SELECT p.category_id,
       sum(p.stock) AS 在庫数,
       COALESCE(sum(t.販売数量), 0) AS 販売数量
FROM products AS p
LEFT JOIN (SELECT product_id, sum(quantity) AS 販売数量
           FROM order_items
           GROUP BY product_id) AS t ON t.product_id = p.id
GROUP BY p.category_id
ORDER BY p.category_id;

-- Q3-4-18
SELECT t.customer_id, t.購入金額
FROM (SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
      FROM orders AS o
      JOIN order_items AS oi ON oi.order_id = o.id
      WHERE o.status <> 'cancelled'
      GROUP BY o.customer_id) AS t
WHERE t.購入金額 > (SELECT avg(t2.購入金額)
                    FROM (SELECT o.customer_id, sum(oi.quantity * oi.unit_price) AS 購入金額
                          FROM orders AS o
                          JOIN order_items AS oi ON oi.order_id = o.id
                          WHERE o.status <> 'cancelled'
                          GROUP BY o.customer_id) AS t2)
ORDER BY t.購入金額 DESC;

-- Q3-4-19
SELECT id, name
FROM customers
WHERE id IN (SELECT o.customer_id
             FROM orders AS o
             JOIN order_items AS oi ON oi.order_id = o.id
             GROUP BY o.id
             HAVING sum(oi.quantity * oi.unit_price) >= 30000)
ORDER BY id;

-- Q3-4-20
SELECT st.name,
       sum(s.quantity * s.unit_price) AS 売上金額,
       round(sum(s.quantity * s.unit_price) * 100.0
             / (SELECT sum(quantity * unit_price) FROM sales), 1) AS 割合
FROM stores AS st
JOIN sales AS s ON s.store = st.name
GROUP BY st.name
ORDER BY st.name;

-- Q3-4-21 1. 注文のある月だけ
SELECT round(avg(t.件数), 2) AS 平均
FROM (SELECT date_trunc('month', ordered_at) AS 月, count(*) AS 件数
      FROM orders
      GROUP BY date_trunc('month', ordered_at)) AS t;

-- Q3-4-21 2. 注文のない月も 0 件として含める
SELECT round(avg(t.件数), 2) AS 平均
FROM (SELECT m.month, count(o.id) AS 件数
      FROM months AS m
      LEFT JOIN orders AS o ON date_trunc('month', o.ordered_at)::date = m.month
      GROUP BY m.month) AS t;

-- Q3-4-22
SELECT c.name AS カテゴリ名, p.name AS 商品名, t.販売数量
FROM (SELECT product_id, sum(quantity) AS 販売数量
      FROM order_items
      GROUP BY product_id) AS t
JOIN products AS p ON p.id = t.product_id
JOIN categories AS c ON c.id = p.category_id
WHERE t.販売数量 = (SELECT max(t2.販売数量)
                    FROM (SELECT oi.product_id, sum(oi.quantity) AS 販売数量
                          FROM order_items AS oi
                          GROUP BY oi.product_id) AS t2
                    JOIN products AS p2 ON p2.id = t2.product_id
                    WHERE p2.category_id = p.category_id)
ORDER BY c.id;

-- Q3-4-23
SELECT c.id, c.name,
       (SELECT o.id
        FROM orders AS o
        WHERE o.customer_id = c.id
        ORDER BY o.ordered_at DESC, o.id DESC
        LIMIT 1) AS 最新の注文id
FROM customers AS c
ORDER BY c.id;

-- Q3-4-24
SELECT s.store, count(*) AS 件数
FROM sales AS s
WHERE s.quantity * s.unit_price > (SELECT avg(s2.quantity * s2.unit_price)
                                   FROM sales AS s2
                                   WHERE s2.store = s.store)
GROUP BY s.store
ORDER BY s.store;

-- Q3-4-25
SELECT o.id, o.ordered_at,
       (SELECT max(o2.ordered_at)
        FROM orders AS o2
        WHERE o2.customer_id = o.customer_id
          AND o2.ordered_at < o.ordered_at) AS 前回の注文日時
FROM orders AS o
WHERE o.customer_id = 17
ORDER BY o.ordered_at;
