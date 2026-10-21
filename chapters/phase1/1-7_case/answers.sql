-- 1-7 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase1\1-7_case\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q1-7-01
SELECT name, price,
       CASE WHEN price >= 5000 THEN '高'
            WHEN price >= 1000 THEN '中'
            ELSE '低'
       END AS 価格帯
FROM products;
-- 別解: BETWEEN で範囲を明示する
SELECT name, price,
       CASE WHEN price >= 5000 THEN '高'
            WHEN price BETWEEN 1000 AND 4999 THEN '中'
            ELSE '低'
       END AS 価格帯
FROM products;

-- Q1-7-02
SELECT id, status,
       CASE status WHEN 'pending' THEN '受付'
                   WHEN 'shipped' THEN '出荷済み'
                   WHEN 'delivered' THEN '配達完了'
                   WHEN 'cancelled' THEN 'キャンセル'
       END AS 状態
FROM orders;

-- Q1-7-03
SELECT name, stock, CASE WHEN stock = 0 THEN '在庫切れ' ELSE '在庫あり' END AS 在庫状況 FROM products;
-- 別解: 単純 CASE
SELECT name, stock, CASE stock WHEN 0 THEN '在庫切れ' ELSE '在庫あり' END AS 在庫状況 FROM products;

-- Q1-7-04
SELECT name, CASE WHEN birth_date IS NULL THEN '未登録' ELSE '登録済み' END AS 誕生日 FROM customers;

-- Q1-7-05
SELECT name, CASE WHEN discontinued_at IS NULL THEN '販売中' ELSE '販売終了' END AS 販売状態 FROM products;

-- Q1-7-06
-- ELSE を省略した場合
SELECT name, price,
       CASE WHEN price >= 5000 THEN '高'
            WHEN price >= 1000 THEN '中'
       END AS 価格帯
FROM products;

-- Q1-7-07
-- 誤答: 範囲の広い条件を先に書く（「高」が出ない）
SELECT name, price,
       CASE WHEN price >= 1000 THEN '中'
            WHEN price >= 5000 THEN '高'
            ELSE '低'
       END AS 価格帯
FROM products;

-- Q1-7-08
-- 誤答: 単純 CASE で NULL を判定しようとする
SELECT name, birth_date,
       CASE birth_date WHEN NULL THEN '未登録' ELSE '登録済み' END AS 誕生日
FROM customers;

-- Q1-7-09
-- 誤答: 数値と文字列の分岐を混ぜる（エラーになる）
SELECT name, CASE WHEN price >= 5000 THEN price ELSE '対象外' END AS 高額商品の価格 FROM products;
SELECT name, CASE WHEN price >= 5000 THEN price::text ELSE '対象外' END AS 高額商品の価格 FROM products;
-- 別解: 数値のまま、対象外は NULL にする
SELECT name, CASE WHEN price >= 5000 THEN price END AS 高額商品の価格 FROM products;

-- Q1-7-10
SELECT id, status, ordered_at
FROM orders
ORDER BY CASE status WHEN 'pending' THEN 1
                     WHEN 'shipped' THEN 2
                     WHEN 'delivered' THEN 3
                     WHEN 'cancelled' THEN 4
         END,
         ordered_at;

-- Q1-7-11
SELECT id, status, shipped_at - ordered_at AS 出荷までの時間,
       CASE WHEN shipped_at IS NULL THEN '未出荷'
            WHEN shipped_at - ordered_at < interval '1 day' THEN '1日未満'
            WHEN shipped_at - ordered_at < interval '2 days' THEN '1日以上2日未満'
            ELSE '2日以上'
       END AS 出荷区分
FROM orders
WHERE id BETWEEN 44 AND 60
ORDER BY id;
-- 誤答: 未出荷の判定がない（未出荷が「2日以上」になる）
SELECT id, status, shipped_at - ordered_at AS 出荷までの時間,
       CASE WHEN shipped_at - ordered_at < interval '1 day' THEN '1日未満'
            WHEN shipped_at - ordered_at < interval '2 days' THEN '1日以上2日未満'
            ELSE '2日以上'
       END AS 出荷区分
FROM orders
WHERE id BETWEEN 54 AND 60
ORDER BY id;

-- Q1-7-12
SELECT id, name, stock, discontinued_at,
       CASE WHEN discontinued_at IS NOT NULL AND stock > 0 THEN '在庫処分'
            WHEN discontinued_at IS NULL AND stock = 0 THEN '欠品（要発注）'
            ELSE '確認'
       END AS 対応
FROM products
WHERE discontinued_at IS NOT NULL OR stock = 0
ORDER BY id;

-- Q1-7-13
SELECT id, payment,
       CASE payment
           WHEN 'cash' THEN '現金'
           WHEN 'card' THEN 'カード'
           WHEN 'qr' THEN 'QR決済'
       END AS 支払い
FROM sales
WHERE id BETWEEN 1 AND 10;

-- Q1-7-14
SELECT id, item, quantity,
       CASE WHEN quantity = 1 THEN '単品' ELSE '複数' END AS 区分
FROM sales
WHERE id BETWEEN 1 AND 10;

-- 別解: 単純 CASE
SELECT id, item, quantity,
       CASE quantity WHEN 1 THEN '単品' ELSE '複数' END AS 区分
FROM sales
WHERE id BETWEEN 1 AND 10;

-- Q1-7-15
SELECT name, prefecture,
       CASE WHEN prefecture IN ('東京都', '神奈川県') THEN '関東'
            WHEN prefecture IN ('大阪府', '京都府') THEN '関西'
            ELSE 'その他'
       END AS 地域
FROM customers;

-- Q1-7-16
SELECT id, store,
       CASE WHEN staff IS NULL THEN '（なし）' ELSE staff END AS 担当
FROM sales
WHERE id BETWEEN 1 AND 10;

-- 別解: COALESCE
SELECT id, store, COALESCE(staff, '（なし）') AS 担当
FROM sales
WHERE id BETWEEN 1 AND 10;

-- Q1-7-17
SELECT name, released_on,
       CASE WHEN released_on >= '2025-01-01' THEN '新商品' ELSE '定番' END AS 区分
FROM products;

-- Q1-7-18
SELECT id, item, quantity * unit_price AS 金額,
       CASE WHEN quantity * unit_price >= 3000 THEN '高額'
            WHEN quantity * unit_price >= 1000 THEN '中'
            ELSE '少額'
       END AS 金額区分
FROM sales
WHERE id BETWEEN 1 AND 10;

-- Q1-7-19
SELECT id, name,
       CASE WHEN referrer_id IS NULL THEN '直接' ELSE '紹介' END AS 登録経路
FROM customers;

-- Q1-7-20
SELECT id, discount,
       CASE WHEN discount IS NULL THEN '記録なし'
            WHEN discount = 0 THEN '値引きなし'
            ELSE '値引きあり'
       END AS 値引き
FROM sales
WHERE id BETWEEN 1 AND 15;

-- 誤答: NULL を ELSE に入れてしまう
SELECT id, discount,
       CASE WHEN discount > 0 THEN '値引きあり' ELSE '値引きなし' END AS 値引き
FROM sales
WHERE id BETWEEN 1 AND 15;

-- Q1-7-21
SELECT id, quantity * unit_price AS 金額, discount,
       quantity * unit_price - CASE WHEN discount IS NULL THEN 0 ELSE discount END AS 値引き後
FROM sales
WHERE id BETWEEN 1 AND 15;

-- 別解: COALESCE
SELECT id, quantity * unit_price AS 金額, discount,
       quantity * unit_price - COALESCE(discount, 0) AS 値引き後
FROM sales
WHERE id BETWEEN 1 AND 15;

-- Q1-7-22
SELECT id, store, payment
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
  AND CASE WHEN store = 'オンライン' THEN payment = 'card'
           ELSE payment = 'cash'
      END;

-- 別解: AND と OR
SELECT id, store, payment
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
  AND ((store = 'オンライン' AND payment = 'card')
       OR (store <> 'オンライン' AND payment = 'cash'));

-- 誤答: 外側の括弧を外す
SELECT id, store, payment, sold_on
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
  AND (store = 'オンライン' AND payment = 'card')
   OR (store <> 'オンライン' AND payment = 'cash')
ORDER BY id
LIMIT 5;

-- Q1-7-23
SELECT id, store, item
FROM sales
WHERE sold_on BETWEEN '2026-06-25' AND '2026-06-30'
ORDER BY CASE store
             WHEN '渋谷店' THEN 1
             WHEN '梅田店' THEN 2
             WHEN '博多店' THEN 3
             WHEN 'オンライン' THEN 4
         END,
         id;

-- Q1-7-24
SELECT id, payment, quantity * unit_price AS 金額,
       CASE payment
           WHEN 'cash' THEN 0
           WHEN 'card' THEN round(quantity * unit_price * 0.03)
           WHEN 'qr' THEN round(quantity * unit_price * 0.02)
       END AS 手数料
FROM sales
WHERE id BETWEEN 1 AND 10;

-- 結果の型を確かめる
SELECT pg_typeof(CASE WHEN true THEN 0 ELSE round(1 * 0.03) END) AS 型;

-- Q1-7-25
SELECT name, email,
       CASE WHEN email ILIKE '%.jp' THEN 'jp' ELSE 'その他' END AS ドメイン
FROM customers;

-- LIKE で書いた場合（Example.JP が「その他」になる）
SELECT name, email,
       CASE WHEN email LIKE '%.jp' THEN 'jp' ELSE 'その他' END AS ドメイン
FROM customers;

-- Q1-7-26
SELECT name, birth_date,
       CASE WHEN birth_date IS NULL THEN '未登録'
            ELSE (EXTRACT(year FROM birth_date)::integer / 10 * 10) || '年代'
       END AS 年代
FROM customers;

-- 別解: 年代ごとに WHEN を並べる
SELECT name, birth_date,
       CASE WHEN birth_date IS NULL THEN '未登録'
            WHEN birth_date < '1970-01-01' THEN '1960年代'
            WHEN birth_date < '1980-01-01' THEN '1970年代'
            WHEN birth_date < '1990-01-01' THEN '1980年代'
            WHEN birth_date < '2000-01-01' THEN '1990年代'
            ELSE '2000年代'
       END AS 年代
FROM customers;

-- Q1-7-27
SELECT id, sold_on, category,
       CASE WHEN category IN ('食品', '飲料') THEN
                CASE WHEN EXTRACT(isodow FROM sold_on) IN (6, 7) THEN '週末割' ELSE '通常' END
            ELSE '対象外'
       END AS 週末割
FROM sales
WHERE sold_on BETWEEN '2026-06-01' AND '2026-06-10';

-- 別解: 1 つの CASE で書く
SELECT id, sold_on, category,
       CASE WHEN category NOT IN ('食品', '飲料') THEN '対象外'
            WHEN EXTRACT(isodow FROM sold_on) IN (6, 7) THEN '週末割'
            ELSE '通常'
       END AS 週末割
FROM sales
WHERE sold_on BETWEEN '2026-06-01' AND '2026-06-10';

-- Q1-7-28
SELECT id, name, category_id, stock, price,
       CASE WHEN category_id = 9 THEN round(price * 1.1)::integer
            WHEN stock >= 100 THEN round(price * 0.9)::integer
       END AS 新価格
FROM products
WHERE category_id = 9 OR stock >= 100
ORDER BY id;

-- WHEN の順序を入れ替えた場合
SELECT id, name, category_id, stock, price,
       CASE WHEN stock >= 100 THEN round(price * 0.9)::integer
            WHEN category_id = 9 THEN round(price * 1.1)::integer
       END AS 新価格
FROM products
WHERE category_id = 9 OR stock >= 100
ORDER BY id;
