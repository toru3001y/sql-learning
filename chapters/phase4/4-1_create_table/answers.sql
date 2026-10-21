-- 4-1 CREATE TABLE と型の選び方 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase4\4-1_create_table\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q4-1-01
BEGIN;
CREATE TABLE work_products (
    id    integer,
    name  text,
    price integer
);
INSERT INTO work_products (id, name, price) VALUES (1, 'ボールペン', 120), (2, 'ノート', 180);
SELECT * FROM work_products;
DROP TABLE work_products;
ROLLBACK;

-- Q4-1-02 'AB' と 'ABC'
BEGIN;
CREATE TABLE work_codes (code varchar(3));
INSERT INTO work_codes VALUES ('AB');
INSERT INTO work_codes VALUES ('ABC');
SELECT code, length(code) FROM work_codes;
ROLLBACK;

-- Q4-1-02 'ABCD'
BEGIN;
CREATE TABLE work_codes (code varchar(3));
INSERT INTO work_codes VALUES ('ABCD');
SELECT 1;
ROLLBACK;

-- Q4-1-03
SELECT 1.1::double precision * 3 AS 浮動小数点, 1.1::numeric * 3 AS numeric;

-- Q4-1-04
BEGIN;
CREATE TABLE work_tasks (
    title  text,
    status text DEFAULT 'todo'
);
INSERT INTO work_tasks (title) VALUES ('教材を読む');
SELECT * FROM work_tasks;
ROLLBACK;

-- Q4-1-05
BEGIN;
CREATE TABLE work_tasks (
    title  text,
    status text DEFAULT 'todo',
    note   text
);
INSERT INTO work_tasks (title) VALUES ('教材を読む');
SELECT * FROM work_tasks;
ROLLBACK;

-- Q4-1-06 DROP TABLE
DROP TABLE work_nothing;

-- Q4-1-06 DROP TABLE IF EXISTS
DROP TABLE IF EXISTS work_nothing;

-- Q4-1-07
SELECT timestamp '2026-03-01 09:00+00' AS timestamp型,
       timestamptz '2026-03-01 09:00+00' AS timestamptz型;

-- Q4-1-08
SELECT sum(x::double precision) AS 浮動小数点, sum(x::numeric) AS numeric
FROM (VALUES (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1), (0.1)) AS t (x);

-- Q4-1-09 integer
SELECT 2147483647 + 1;

-- Q4-1-09 bigint
SELECT 2147483647::bigint + 1;

-- Q4-1-10 123.456 と 123.454
BEGIN;
CREATE TABLE work_amounts (amount numeric(5, 2));
INSERT INTO work_amounts VALUES (123.456), (123.454);
SELECT amount FROM work_amounts;
ROLLBACK;

-- Q4-1-10 1234.5
BEGIN;
CREATE TABLE work_amounts (amount numeric(5, 2));
INSERT INTO work_amounts VALUES (1234.5);
ROLLBACK;

-- Q4-1-11
BEGIN;
CREATE TABLE work_payments (
    id      bigint,
    paid_at timestamptz,
    amount  numeric(12, 2),
    method  text,
    memo    text
);
SELECT column_name, data_type FROM information_schema.columns
WHERE table_name = 'work_payments'
ORDER BY ordinal_position;
ROLLBACK;

-- Q4-1-12
BEGIN;
CREATE TABLE work_customers (
    id            bigint      NOT NULL,
    name          text        NOT NULL,
    email         text        NOT NULL,
    prefecture    text        NOT NULL,
    birth_date    date,
    registered_at timestamptz NOT NULL,
    referrer_id   bigint
);
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name IN ('customers', 'work_customers')
ORDER BY column_name, table_name;
ROLLBACK;

-- Q4-1-13
BEGIN;
CREATE TABLE work_temp (x integer);
ROLLBACK;
SELECT * FROM work_temp;
