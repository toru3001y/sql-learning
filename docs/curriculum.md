# SQL学習カリキュラム（PostgreSQL 18）

全12 Phase・56章の確定版。Phase 0〜4 の章設計は `design-phase0-4.md` を参照。

## 方針

- **対象バージョン**: PostgreSQL 18
  - 2026-09 時点で、postgresql.org の Versioning Policy では 18 系が最新の安定版（18.6）、19 は Beta 段階
  - 根拠: https://www.postgresql.org/support/versioning/ （作成時に再確認すること）
- **実行環境**: Docker Desktop 上の PostgreSQL 18（ホストの `localhost:25432` で公開）
- **SQL の実行**: 学習者は Windows の A5:SQL Mk-2 から接続し、SQL エディタに直接書いて実行する
- **学習の重点**: アプリ開発者として使いこなすこと
  - Phase 6（トランザクション）・8（パフォーマンス）・10（Java 連携）を厚めにする
  - Phase 9 は軽めにする
- **題材**: 1つの業務ドメイン（受注管理）のスキーマを通しで使う
- **総合演習**: 今後開発予定のカンバンボードを題材にする
- **各章の構成**: 学習目標 → 解説 → 例題 SQL と実行結果 → 演習 → 解答・解説 → 参照した公式ドキュメント

## Phase 0 環境構築（Docker Desktop + A5:SQL Mk-2）

- 0-1 公式イメージで PostgreSQL 18 のコンテナを起動する（docker compose、データの永続化）
- 0-2 psql の基本操作（環境構築に必要な範囲）
- 0-3 DB とロールの作成、学習用スキーマとサンプルデータの投入
- 0-4 A5:SQL Mk-2 からの接続と、学習の前提の実機確認（必須）

## Phase 1 単一テーブルの検索

- 1-1 SELECT / FROM / 列の別名
- 1-2 WHERE と比較・論理演算子、LIKE / BETWEEN / IN
- 1-3 NULL と三値論理、IS NULL、COALESCE
- 1-4 ORDER BY と LIMIT / OFFSET
- 1-5 データ型の基本と型変換（CAST）
- 1-6 文字列・数値・日付時刻の関数
- 1-7 CASE 式

## Phase 2 集計

- 2-1 集約関数と NULL の扱い
- 2-2 GROUP BY / HAVING
- 2-3 DISTINCT
- 2-4 句の論理的な評価順序

## Phase 3 複数テーブル

- 3-1 INNER JOIN
- 3-2 外部結合（LEFT / RIGHT / FULL）と、ON 句と WHERE 句の違い
- 3-3 自己結合と CROSS JOIN
- 3-4 サブクエリ（スカラー / IN / 相関）
- 3-5 EXISTS / NOT EXISTS と、NOT IN を使うときの注意点
- 3-6 集合演算（UNION / INTERSECT / EXCEPT）

## Phase 4 データ操作とDDL

- 4-1 CREATE TABLE と主要データ型の選び方
- 4-2 制約（NOT NULL / UNIQUE / CHECK / PK / FK）
- 4-3 IDENTITY 列とシーケンス
- 4-4 INSERT / UPDATE / DELETE
- 4-5 RETURNING
- 4-6 UPSERT（INSERT ... ON CONFLICT）
- 4-7 ALTER TABLE によるスキーマ変更

## Phase 5 テーブル設計

- 5-1 正規化（第1〜第3正規形）と、あえて非正規化する判断
- 5-2 ER図
- 5-3 主キー設計（自然キーと代理キー、UUID を使う場合）
- 5-4 外部キーの参照動作（ON DELETE など）
- 5-5 設計のアンチパターン

## Phase 6 トランザクション

2セッションを並行して実行する演習を中心に進める。

- 6-1 ACID、BEGIN / COMMIT / ROLLBACK、SAVEPOINT
- 6-2 分離レベルと、それぞれで起きうる異常
- 6-3 MVCC の仕組み
- 6-4 行ロック（SELECT ... FOR UPDATE など）と楽観ロック
- 6-5 デッドロック

## Phase 7 応用クエリ

- 7-1 CTE
- 7-2 再帰CTE（階層データの扱い）
- 7-3 ウィンドウ関数（ランキング、累計、前後の行の参照）
- 7-4 LATERAL
- 7-5 JSONB
- 7-6 配列型

## Phase 8 パフォーマンス

- 8-1 インデックスの基礎（B-tree）
- 8-2 複合インデックス・部分インデックス・式インデックス
- 8-3 B-tree 以外のインデックス（GIN など）の用途
- 8-4 EXPLAIN / EXPLAIN ANALYZE の読み方
- 8-5 統計情報と ANALYZE、VACUUM の概要
- 8-6 典型的なチューニング（OFFSET 方式とキーセット方式のページネーションなど）

Phase 8 では、大量データの生成方法も含めて別途データを用意する。

## Phase 9 DBオブジェクトと運用（軽め）

- 9-1 ビューとマテリアライズドビュー
- 9-2 関数とトリガー（概要と、使うべきかどうかの判断）
- 9-3 ロールと権限（アプリ用ロールに最小権限を与える）
- 9-4 pg_dump / pg_restore によるバックアップとリストア

## Phase 10 アプリ連携

- 10-1 JDBC と PreparedStatement、SQLインジェクション対策
- 10-2 Spring Boot と JdbcTemplate
- 10-3 Spring Data JPA が発行する SQL の確認と N+1 問題
- 10-4 @Transactional と DB トランザクションの対応関係
- 10-5 Flyway によるマイグレーション
- 10-6 DB を使うテスト（Testcontainers などの採用は章の作成時に判断）

## Phase 11 総合演習：カンバンボード

- 11-1 要件の整理から ER 設計まで
- 11-2 DDL とマイグレーションの作成
- 11-3 主要クエリ（ボードの表示、カード移動に伴う並び順の更新、集計）
- 11-4 インデックス設計と EXPLAIN による検証
