-- 4-7 ALTER TABLE 解答
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase4\4-7_alter_table\answers.sql | docker compose exec -T db psql -U learner -d shop
-- よくある誤り（エラーになる文）も含むので、ON_ERROR_STOP は設定しない。

\pset null '(null)'

-- Q4-7-01
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN phone text;
SELECT * FROM work_members WHERE id <= 3 ORDER BY id;
ROLLBACK;

-- Q4-7-02
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN status text DEFAULT 'active';
SELECT status, count(*) FROM work_members GROUP BY status;
ROLLBACK;

-- Q4-7-03
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members RENAME COLUMN prefecture TO pref;
SELECT prefecture FROM work_members;
ROLLBACK;

-- Q4-7-04
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN phone text;
ALTER TABLE work_members DROP COLUMN phone;
SELECT column_name FROM information_schema.columns
WHERE table_name = 'work_members' ORDER BY ordinal_position;
ROLLBACK;

-- Q4-7-05
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN status text DEFAULT 'active';
ALTER TABLE work_members ALTER COLUMN status SET DEFAULT 'trial';
INSERT INTO work_members (id, name, prefecture) VALUES (21, '新規 会員', '東京都');
SELECT id, status FROM work_members WHERE id IN (1, 21) ORDER BY id;
ROLLBACK;

-- Q4-7-06 エラーになる例
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN member_rank text NOT NULL;
ROLLBACK;

-- Q4-7-06 1. すべて standard
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN member_rank text NOT NULL DEFAULT 'standard';
SELECT member_rank, count(*) FROM work_members GROUP BY member_rank;
ROLLBACK;

-- Q4-7-06 2. 東京都は gold
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN member_rank text;
UPDATE work_members SET member_rank = CASE WHEN prefecture = '東京都' THEN 'gold' ELSE 'standard' END;
ALTER TABLE work_members ALTER COLUMN member_rank SET NOT NULL;
SELECT member_rank, count(*) FROM work_members GROUP BY member_rank ORDER BY member_rank;
ROLLBACK;

-- Q4-7-07
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD CONSTRAINT work_members_name_key UNIQUE (name);
ROLLBACK;

-- Q4-7-07 重複している名前を調べる
SELECT name, count(*)
FROM customers
GROUP BY name
HAVING count(*) > 1;

-- Q4-7-08
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD CONSTRAINT prefecture_not_empty CHECK (prefecture <> '');
INSERT INTO work_members (id, name, prefecture) VALUES (21, '新規 会員', '');
ROLLBACK;

-- Q4-7-09
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD CONSTRAINT id_max CHECK (id <= 100);
ALTER TABLE work_members ADD CONSTRAINT id_max_10 CHECK (id <= 10);
ROLLBACK;

-- Q4-7-10 order_items の制約
SELECT constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE table_name = 'order_items'
ORDER BY constraint_name;

-- Q4-7-10 work_members の主キーを削除する
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
SELECT constraint_name FROM information_schema.table_constraints
WHERE table_name = 'work_members' AND constraint_type = 'PRIMARY KEY';
ALTER TABLE work_members DROP CONSTRAINT work_members_pkey;
SELECT constraint_name FROM information_schema.table_constraints
WHERE table_name = 'work_members' AND constraint_type = 'PRIMARY KEY';
ROLLBACK;

-- Q4-7-11
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members RENAME TO work_people;
SELECT count(*) FROM work_people;
ROLLBACK;

-- Q4-7-12
BEGIN;
CREATE TABLE work_events (id integer PRIMARY KEY, happened text);
INSERT INTO work_events VALUES (1, '2026-06-01'), (2, '2026-06-15'), (3, '不明');
ALTER TABLE work_events ALTER COLUMN happened TYPE date
USING CASE WHEN happened = '不明' THEN NULL ELSE happened::date END;
SELECT id, happened FROM work_events ORDER BY id;
ROLLBACK;

-- Q4-7-12 誤答: CASE を使わない
BEGIN;
CREATE TABLE work_events (id integer PRIMARY KEY, happened text);
INSERT INTO work_events VALUES (1, '2026-06-01'), (2, '2026-06-15'), (3, '不明');
ALTER TABLE work_events ALTER COLUMN happened TYPE date USING happened::date;
ROLLBACK;

-- Q4-7-13
BEGIN;
CREATE TABLE work_members (id bigint PRIMARY KEY, name text NOT NULL, prefecture text NOT NULL);
INSERT INTO work_members (id, name, prefecture) SELECT id, name, prefecture FROM customers;
ALTER TABLE work_members ADD COLUMN region text;
UPDATE work_members
SET region = CASE WHEN prefecture IN ('東京都', '神奈川県') THEN '関東'
                  WHEN prefecture IN ('大阪府', '京都府') THEN '関西'
                  ELSE 'その他' END;
ALTER TABLE work_members ALTER COLUMN region SET NOT NULL;
SELECT region, count(*) FROM work_members GROUP BY region ORDER BY region;
ROLLBACK;
