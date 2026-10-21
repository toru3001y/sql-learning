-- 0-4 解答（psql で実行できる部分だけ。A5M2 での表示は各自の実機確認で記録する）
-- 標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase0\0-4_a5m2\answers.sql | docker compose exec -T db psql -U learner -d shop

\pset null '(null)'

-- Q0-4-01（psql からはソケット接続なので inet_client_addr は NULL になる）
SELECT version(), current_user, current_database(), inet_client_addr();
SHOW TimeZone;
SELECT id, ordered_at FROM orders WHERE id IN (25, 43) ORDER BY id;

-- Q0-4-02
SELECT 1 AS first;
SELECT 2 AS second;
SELECT 3 AS third;

-- Q0-4-03
SELECT NULL AS a, '' AS b;

-- Q0-4-05（psql での同じ操作。A5M2 の結果と比べるための基準）
BEGIN;
UPDATE customers SET name = 'ロールバックテスト' WHERE id = 1;
ROLLBACK;
SELECT id, name FROM customers WHERE id = 1;
