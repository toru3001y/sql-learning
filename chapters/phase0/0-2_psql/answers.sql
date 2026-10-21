-- 0-2 解答（SQL で実行できる部分だけ）
-- chapters/ はコンテナにマウントしていないので、標準入力から流す（PowerShell 7。Windows PowerShell 5.1 では日本語が化ける）:
--   Get-Content -Raw chapters\phase0\0-2_psql\answers.sql | docker compose exec -T db psql -U postgres

-- Q0-2-01
\conninfo

-- Q0-2-02
\l
\du

-- Q0-2-03
SELECT NULL AS a, '' AS b;
\pset null '(null)'
SELECT NULL AS a, '' AS b;
