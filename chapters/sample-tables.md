# サンプルのテーブル

教材の例題と演習で使うテーブルと、`answers.md` の実行結果の見方を、このファイルにまとめています。テーブルの定義は `sql/schema.sql`、データは `sql/seed.sql` にあります。

## answers.md の実行結果と、A5M2 の表示の違い

各章の `answers.md` に載せている実行結果は、コンテナ内の psql で取得したものです。A5M2 の結果の表示とは、見た目が次のように違います（0-4 で確認）。

| 項目 | answers.md（psql） | A5M2 |
|---|---|---|
| 行数 | 最後に `(20 rows)` のように表示される（psql の表示） | 結果の表の行数で確認する |
| NULL | `(null)` | 薄い色の `« NULL »` |
| 空文字列 | 空欄 | 空欄 |
| timestamptz | `2025-10-01 00:15:00+09` | `2025/10/01 0:15:00` |

値そのものは同じです。見た目の違いだけなので、読み替えてください。

## 論理名（日本語の項目名）

どのテーブルとどの列にも、日本語の論理名をコメントとして付けています（`sql/schema.sql` の末尾の `COMMENT ON`）。A5M2 のテーブルエディタでツールバーの「論理名で表示」にチェックを入れると、列名が論理名で表示されます。ER 図を割り当てていなければ、A5M2 はこのコメントを論理名として使います（[A5M2 ヘルプ「論理名で列名を表示」](https://a5m2.mmatsubara.com/help/TableEditor/logicalName.html)）。

SQL の中では、論理名ではなく列名（`name` や `price` など）を使います。

## 受注管理（Phase 1 以降で使用）

### テーブルの一覧

| テーブル | 内容 | 主な列 |
|---|---|---|
| customers | 顧客（20 件） | id, name, email, prefecture（都道府県）, birth_date（誕生日。未登録は NULL）, registered_at（登録日時）, referrer_id（紹介者の顧客 id。いなければ NULL） |
| categories | 商品カテゴリ（10 件） | id, name, parent_id（親カテゴリの id。最上位は NULL） |
| products | 商品（30 件） | id, category_id, name, price（現在の価格・円）, stock（在庫数）, released_on（発売日）, discontinued_at（販売終了日時。販売中は NULL） |
| orders | 注文（60 件） | id, customer_id, ordered_at（注文日時）, status（pending / shipped / delivered / cancelled）, shipped_at（出荷日時。未出荷は NULL） |
| order_items | 注文明細（146 件） | order_id, line_no（明細の行番号）, product_id, quantity（数量）, unit_price（注文時点の単価・円） |

### テーブルどうしの関係

テーブルどうしの関係は、次のとおりです（矢印は「参照している」向き）。

```
customers ←── orders ←── order_items ──→ products ──→ categories
    ↑ referrer_id（紹介者）                                  ↑ parent_id（親カテゴリ）
    └── customers                                            └── categories
```

## 店舗の売上（1-7 の追加問題と、Phase 2 以降で使用）

集計の練習用のテーブルです。受注管理のテーブルとは関係を持たず、1 枚だけで使います。店舗名や分類を文字列で直接持っているので、JOIN を使わずに色々な切り口で集計できます。

| テーブル | 内容 | 主な列 |
|---|---|---|
| sales | 店舗の売上（120 件。2026-04-01〜2026-06-30） | id, sold_on（売上日）, store（店舗名）, staff（担当者。オンラインは NULL）, category（分類）, item（品名）, quantity（数量）, unit_price（単価・円）, discount（値引き額・円。値引きの記録がなければ NULL）, payment（cash / card / qr） |

- 店舗は `渋谷店` / `梅田店` / `博多店` / `オンライン` の 4 つ、分類は `食品` / `飲料` / `雑貨` / `書籍` の 4 つです。
- 金額（値引き前）は `quantity * unit_price` で計算します。
- discount には、NULL（記録なし）と 0（値引きなしと記録）の両方が入っています。

## 結合の練習用（Phase 3 以降で使用）

| テーブル | 内容 | 主な列 |
|---|---|---|
| stores | 店舗マスタ（4 件） | id, name（店舗名。sales.store と同じ表記）, prefecture（都道府県）, opened_on（開店日） |
| price_ranges | 価格帯（4 件） | id, label（価格帯の名前）, min_price（この価格以上）, max_price（この価格以下） |
| months | 月の一覧（18 件。2025-01〜2026-06） | month（月の初日。date） |

- stores には、実店舗の渋谷店・梅田店・博多店と、2026-07-01 開店の新宿店が入っています。
  - オンラインは実店舗ではないので、stores にはありません。
  - 新宿店は開店前なので、sales に売上がありません。
- sales と stores は、`sales.store = stores.name` で結合します（外部キーはありません）。
- price_ranges は、`price BETWEEN min_price AND max_price` のように、範囲で結合します。
- months は、orders の注文がある期間の月の一覧です。注文のない月（2025-08）も入っています。

## JSONB の練習用（7-5 以降で使用）

| テーブル | 内容 | 主な列 |
|---|---|---|
| product_specs | 商品の仕様（16 件） | product_id（products の id）, specs（jsonb。カテゴリごとに項目が違う） |
| app_events | アプリの操作ログ（40 件。2026-06-18〜06-30） | id, occurred_at（発生日時）, event_type（login / search / page_view / add_to_cart / remove_from_cart / purchase / logout）, payload（jsonb。イベントの種類ごとに形が違う） |

- product_specs の specs の例
  - キーボード: `{"layout": "JIS", "switch": "赤軸", "wireless": false, "colors": ["黒", "白"], "keys": 108}`
  - 書籍: `{"format": "紙", "pages": 320, "authors": ["山田 一郎"], "published": "2023-04-01"}`
  - 商品によって、ないキーがあります（switch がないキーボード、battery がない商品など）。商品 7 の dpi は JSON の null です。
- app_events の payload の例
  - search: `{"customer_id": 15, "keyword": "キーボード", "filters": {"price_max": 15000, "wireless": false}, "results": 3}`
  - purchase: `{"customer_id": 15, "order_id": 58, "items": [{"product_id": 25, "quantity": 3, "unit_price": 980}, ...], "coupon": null}`
  - ログインしていない操作には customer_id がありません。purchase の order_id は、orders の注文 58・59・60 に対応しています。
