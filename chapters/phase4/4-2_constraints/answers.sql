-- 4-2 制約 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase4\4-2_constraints\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q4-2-01
BEGIN;
CREATE TABLE work_members (
    id   integer NOT NULL,
    name text    NOT NULL
);
INSERT INTO work_members (id) VALUES (1);
ROLLBACK;

-- Q4-2-02
BEGIN;
CREATE TABLE work_members (email text UNIQUE);
INSERT INTO work_members VALUES ('a@example.com');
INSERT INTO work_members VALUES ('a@example.com');
ROLLBACK;

-- Q4-2-03 数量 1
BEGIN;
CREATE TABLE work_order_items (
    order_id integer,
    quantity integer CHECK (quantity > 0)
);
INSERT INTO work_order_items VALUES (1, 1);
SELECT * FROM work_order_items;
ROLLBACK;

-- Q4-2-03 数量 0
BEGIN;
CREATE TABLE work_order_items (
    order_id integer,
    quantity integer CHECK (quantity > 0)
);
INSERT INTO work_order_items VALUES (1, 0);
ROLLBACK;

-- Q4-2-04 同じ id を 2 回
BEGIN;
CREATE TABLE work_members (id integer PRIMARY KEY, name text);
INSERT INTO work_members VALUES (1, '山田');
INSERT INTO work_members VALUES (1, '鈴木');
ROLLBACK;

-- Q4-2-04 id に NULL
BEGIN;
CREATE TABLE work_members (id integer PRIMARY KEY, name text);
INSERT INTO work_members VALUES (NULL, '佐藤');
ROLLBACK;

-- Q4-2-05
BEGIN;
CREATE TABLE work_categories (id integer PRIMARY KEY, name text NOT NULL);
CREATE TABLE work_items (
    id          integer PRIMARY KEY,
    category_id integer NOT NULL REFERENCES work_categories (id)
);
INSERT INTO work_categories VALUES (1, '文具');
INSERT INTO work_items VALUES (10, 1);
INSERT INTO work_items VALUES (11, 2);
ROLLBACK;

-- Q4-2-06
BEGIN;
INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price)
VALUES (1, 9, 1, 0, 1000);
ROLLBACK;

-- Q4-2-07 UNIQUE
BEGIN;
CREATE TABLE work_codes (code text UNIQUE);
INSERT INTO work_codes VALUES (NULL);
INSERT INTO work_codes VALUES (NULL);
SELECT count(*) FROM work_codes;
ROLLBACK;

-- Q4-2-07 UNIQUE NULLS NOT DISTINCT
BEGIN;
CREATE TABLE work_codes (code text UNIQUE NULLS NOT DISTINCT);
INSERT INTO work_codes VALUES (NULL);
INSERT INTO work_codes VALUES (NULL);
ROLLBACK;

-- Q4-2-08 CHECK だけ
BEGIN;
CREATE TABLE work_prices (price integer CHECK (price >= 0));
INSERT INTO work_prices VALUES (NULL);
SELECT * FROM work_prices;
ROLLBACK;

-- Q4-2-08 NOT NULL も付ける
BEGIN;
CREATE TABLE work_prices (price integer NOT NULL CHECK (price >= 0));
INSERT INTO work_prices VALUES (NULL);
ROLLBACK;

-- Q4-2-09
BEGIN;
CREATE TABLE work_order_lines (
    order_id integer,
    line_no  integer,
    PRIMARY KEY (order_id, line_no)
);
INSERT INTO work_order_lines VALUES (1, 1);
INSERT INTO work_order_lines VALUES (1, 2);
INSERT INTO work_order_lines VALUES (1, 1);
ROLLBACK;

-- Q4-2-10 顧客 1
BEGIN;
DELETE FROM customers WHERE id = 1;
ROLLBACK;

-- Q4-2-10 顧客 20
BEGIN;
DELETE FROM customers WHERE id = 20;
SELECT count(*) FROM customers;
ROLLBACK;

-- Q4-2-11 名前を付けた場合
BEGIN;
CREATE TABLE work_prices (
    price integer CONSTRAINT price_must_be_positive CHECK (price > 0)
);
INSERT INTO work_prices VALUES (0);
ROLLBACK;

-- Q4-2-11 名前を付けない場合
BEGIN;
CREATE TABLE work_prices (price integer CHECK (price > 0));
INSERT INTO work_prices VALUES (0);
ROLLBACK;

-- Q4-2-12
BEGIN;
CREATE TABLE work_discounts (
    price    integer,
    discount integer CHECK (discount >= 0),
    CHECK (discount <= price)
);
INSERT INTO work_discounts VALUES (1000, 1200);
ROLLBACK;

-- Q4-2-13
BEGIN;
CREATE TABLE work_reviews (
    id          integer PRIMARY KEY,
    customer_id bigint REFERENCES customers (id)
);
DROP TABLE order_items, orders, products, categories, customers, sales, stores, price_ranges, months, product_specs, app_events;
ROLLBACK;

-- Q4-2-14 テーブルを作って正しい行を追加する
BEGIN;
CREATE TABLE work_sales (
    id         integer PRIMARY KEY,
    sold_on    date    NOT NULL,
    quantity   integer NOT NULL CONSTRAINT quantity_positive CHECK (quantity >= 1),
    unit_price integer NOT NULL CONSTRAINT unit_price_not_negative CHECK (unit_price >= 0),
    payment    text    NOT NULL CONSTRAINT payment_valid CHECK (payment IN ('cash', 'card', 'qr')),
    discount   integer,
    CONSTRAINT discount_valid CHECK (discount >= 0 AND discount <= quantity * unit_price)
);
INSERT INTO work_sales VALUES (1, '2026-06-01', 2, 500, 'cash', NULL);
INSERT INTO work_sales VALUES (2, '2026-06-01', 1, 800, 'card', 100);
SELECT * FROM work_sales;
ROLLBACK;

-- Q4-2-14 payment の違反
BEGIN;
CREATE TABLE work_sales (
    id         integer PRIMARY KEY,
    sold_on    date    NOT NULL,
    quantity   integer NOT NULL CONSTRAINT quantity_positive CHECK (quantity >= 1),
    unit_price integer NOT NULL CONSTRAINT unit_price_not_negative CHECK (unit_price >= 0),
    payment    text    NOT NULL CONSTRAINT payment_valid CHECK (payment IN ('cash', 'card', 'qr')),
    discount   integer,
    CONSTRAINT discount_valid CHECK (discount >= 0 AND discount <= quantity * unit_price)
);
INSERT INTO work_sales VALUES (3, '2026-06-01', 1, 800, 'point', NULL);
ROLLBACK;

-- Q4-2-14 discount の違反
BEGIN;
CREATE TABLE work_sales (
    id         integer PRIMARY KEY,
    sold_on    date    NOT NULL,
    quantity   integer NOT NULL CONSTRAINT quantity_positive CHECK (quantity >= 1),
    unit_price integer NOT NULL CONSTRAINT unit_price_not_negative CHECK (unit_price >= 0),
    payment    text    NOT NULL CONSTRAINT payment_valid CHECK (payment IN ('cash', 'card', 'qr')),
    discount   integer,
    CONSTRAINT discount_valid CHECK (discount >= 0 AND discount <= quantity * unit_price)
);
INSERT INTO work_sales VALUES (4, '2026-06-01', 1, 800, 'cash', 900);
ROLLBACK;
