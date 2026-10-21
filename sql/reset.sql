-- 学習用スキーマの作り直しとサンプルデータの再投入
-- psql 専用（\set / \ir を使う）。学習用 DB（shop）に learner で接続して実行する。
--   docker compose exec -T db psql -U learner -d shop -f /sql/reset.sql
-- 削除するのは下の 11 テーブルだけ。学習中に自分で作ったテーブルは残る。

\set ON_ERROR_STOP on

BEGIN;

DROP TABLE IF EXISTS order_items, orders, products, categories, customers, sales, stores, price_ranges, months, product_specs, app_events;

\ir schema.sql
\ir seed.sql

COMMIT;
