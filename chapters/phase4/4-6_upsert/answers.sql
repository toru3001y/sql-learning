-- 4-6 UPSERT 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase4\4-6_upsert\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q4-6-01
BEGIN;
INSERT INTO months (month) VALUES ('2026-06-01'), ('2026-07-01')
ON CONFLICT DO NOTHING;
SELECT month FROM months WHERE month >= '2026-06-01' ORDER BY month;
ROLLBACK;

-- Q4-6-02
BEGIN;
INSERT INTO months (month) VALUES ('2026-06-01'), ('2026-07-01');
SELECT 1;
ROLLBACK;

-- Q4-6-03
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;

-- Q4-6-04
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;

-- Q4-6-05
BEGIN;
INSERT INTO stores (name, prefecture, opened_on)
VALUES ('渋谷店', '東京都', '2018-04-01')
ON CONFLICT DO NOTHING
RETURNING name;
ROLLBACK;

-- Q4-6-06
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock AS w (product_id, stock)
VALUES (2, 5), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = w.stock + EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
INSERT INTO work_stock AS w (product_id, stock)
VALUES (2, 5), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = w.stock + EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;

-- Q4-6-07
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (1, 10), (2, 25)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock
WHERE work_stock.stock <> EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;

-- Q4-6-08
BEGIN;
CREATE TABLE work_items (id integer, name text);
INSERT INTO work_items VALUES (1, 'A')
ON CONFLICT (id) DO NOTHING;
ROLLBACK;

-- Q4-6-09
BEGIN;
CREATE TABLE work_stock (
    product_id integer,
    stock      integer NOT NULL,
    CONSTRAINT work_stock_pk PRIMARY KEY (product_id)
);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT ON CONSTRAINT work_stock_pk DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;

-- Q4-6-10
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT DO UPDATE SET stock = EXCLUDED.stock;
ROLLBACK;

-- Q4-6-11
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (3, 30)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock
RETURNING product_id, old.stock AS old_stock, new.stock AS new_stock,
          CASE WHEN old.stock IS NULL THEN '追加' ELSE '更新' END AS 処理;
ROLLBACK;

-- Q4-6-12 誤答
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (2, 40)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
ROLLBACK;

-- Q4-6-12
BEGIN;
CREATE TABLE work_stock (product_id integer PRIMARY KEY, stock integer NOT NULL);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
INSERT INTO work_stock (product_id, stock)
SELECT DISTINCT ON (t.product_id) t.product_id, t.stock
FROM (VALUES (1, 2, 25), (2, 2, 40)) AS t (seq, product_id, stock)
ORDER BY t.product_id, t.seq DESC
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
SELECT * FROM work_stock ORDER BY product_id;
ROLLBACK;

-- Q4-6-13
BEGIN;
CREATE TABLE work_codes (
    id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text UNIQUE
);
INSERT INTO work_codes (code) VALUES ('A');
INSERT INTO work_codes (code) VALUES ('A') ON CONFLICT DO NOTHING;
INSERT INTO work_codes (code) VALUES ('B');
SELECT * FROM work_codes ORDER BY id;
ROLLBACK;
