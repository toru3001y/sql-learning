# Phase 7 章設計（7-1・7-3・7-5。承認: 2026-09-26）

利用者の指示で、Phase 5・6 より先に作る。7-2（再帰 CTE）・7-4（LATERAL）・7-6（配列型）は未設計。

## 共通

- 問題数は各章 20〜25 問（配分の目安: ★ 4 割 / ★★ 4 割 / ★★★ 2 割）
- 前の章の問題を書き直す題材を入れる（3-4 の Q3-4-18・22 を CTE で、Q3-4-25 を lag で、1-4 の同順位をウィンドウ関数で）
- Phase 5・6 に関わる内容は予告にとどめる
- 1 章ずつ作成し、確認をもらう（7-1 → 7-3 → 7-5）

## 7-1 CTE（20 問）

| 学習目標 | 主な内容 |
|---|---|
| WITH 句で問い合わせを段階に分けて書ける | WITH の基本、複数の CTE と前の CTE の参照、サブクエリとの比較、同じ CTE を 2 回使う、MATERIALIZED / NOT MATERIALIZED の概要、データを変更する文を WITH に書く（RETURNING と組み合わせる）、再帰 CTE は紹介のみ（7-2） |

## 7-3 ウィンドウ関数（25 問）

| 学習目標 | 主な内容 |
|---|---|
| 行を減らさずに、順位・累計・前後の行の値を求められる | 集約関数との違い、OVER () と PARTITION BY、row_number / rank / dense_rank、グループごとの上位 N 件（WHERE に書けない理由）、累計と移動平均（フレーム、既定のフレームの落とし穴）、lag / lead、first_value / last_value（last_value の落とし穴）、割合、WINDOW 句、ntile |

## 7-5 JSONB（22 問）

| 学習目標 | 主な内容 |
|---|---|
| JSONB の列から値を取り出し、絞り込み・展開・組み立て・更新ができる。JSONB に入れるべきかを判断できる | json と jsonb、`->` / `->>` / `#>` / `#>>`、型の変換、`@>` と `?` / `?|` / `?&`、jsonb_array_elements / jsonb_each（暗黙の LATERAL は最小限）、jsonb_build_object / jsonb_agg、jsonb_set / `||` / `-`、JSON の null と SQL の NULL、列にすべき項目の判断（GIN は Phase 8） |

追加するテーブル:

| テーブル | 内容 |
|---|---|
| product_specs | 商品の仕様（product_id → products、specs jsonb）。約 15 商品。カテゴリごとにキーが違う。キーがない商品、JSON の null の値がある商品も入れる |
| app_events | アプリの操作ログ（id, occurred_at, event_type, payload jsonb）。約 40 行。検索（入れ子の条件）、カートへの追加、購入（明細の配列）など |
