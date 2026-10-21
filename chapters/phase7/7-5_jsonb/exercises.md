# 7-5 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。product_specs と app_events の中身の例は [サンプルのテーブル](../../sample-tables.md) を参照してください。データを変更する問題は、`BEGIN;` 〜 `ROLLBACK;` の中で実行してください。

## Q7-5-01 ★

product_specs のうち layout のキーを持つ商品について、商品 id と layout の値（text）を表示してください。

## Q7-5-02 ★

商品 17 の specs から pages の値を、`->` と `->>` の 2 通りで取り出し、`pg_typeof` で結果の型を確かめてください。

## Q7-5-03 ★

app_events の検索（event_type が 'search'）のイベントについて、id と検索キーワード（keyword）を、id の順に表示してください。

## Q7-5-04 ★

検索のイベントについて、id と、filters の中の price_max の値（text）を表示してください。`#>>` を使います。price_max がない検索は NULL のままでかまいません。

## Q7-5-05 ★

ワイヤレス（wireless が true）の商品の、商品 id と商品名を表示してください。`@>` を使い、products と結合して商品名を出します。

## Q7-5-06 ★

battery のキーを持つ商品の、商品 id と battery の値（jsonb）を表示してください。

## Q7-5-07 ★

colors の配列に「白」を含む商品の、商品 id と colors を表示してください。

## Q7-5-08 ★

ログインしていない操作（payload に customer_id のキーがないイベント）の、id・event_type・payload を表示してください。

## Q7-5-09 ★

商品 7 の specs について、wireless・dpi・buttons・colors のそれぞれの値の JSON の型を、`jsonb_typeof` で表示してください。

## Q7-5-10 ★★

ページ数（pages）が 300 以上の書籍の、商品 id・商品名・ページ数を、ページ数の多い順に表示してください。

## Q7-5-11 ★★

容量（volume_ml）が 1000 以上の飲料を探そうとして、次の SQL を書きました。実行して結果を確かめ、何がおかしいかと、その理由を説明してください。そのうえで直してください。

```sql
SELECT product_id, specs ->> 'volume_ml' AS volume_ml
FROM product_specs
WHERE specs ->> 'volume_ml' >= '1000';
```

## Q7-5-12 ★★

マウス（商品 5〜8）について、product_specs に行がある商品の dpi を、次の 3 つに分けて表示してください（列名は「dpi の状態」）。

- dpi のキーがあり、値が数値: その値
- dpi のキーがあり、値が JSON の null: 「未公表」
- dpi のキーがない: 「項目なし」

## Q7-5-13 ★★

colors の配列を展開して、色ごとに、その色がある商品の数を、数の多い順に表示してください。

## Q7-5-14 ★★

app_events のイベントの種類ごとに、件数と、そのうちログインしている（payload に customer_id がある）件数を表示してください。

## Q7-5-15 ★★

検索のイベントについて、検索キーワードごとの検索回数と、検索結果の件数（results）の平均を表示してください。

## Q7-5-16 ★★

カートに追加（add_to_cart）したイベントについて、顧客ごとに、追加した商品 id の配列を jsonb_agg で作り、顧客 id とともに表示してください。配列の中は、イベントの発生日時の順にします。

## Q7-5-17 ★★

飲料（category_id が 9）の商品について、`{"id": 商品id, "name": 商品名, "price": 価格}` の形の jsonb を、jsonb_build_object で 1 商品 1 行で作ってください。

## Q7-5-18 ★★

商品 1 の specs に、`"keys": 109` を上書きし、`"weight_g": 980` を追加し、`"switch"` を削除した結果を、1 つの UPDATE で作ってください。RETURNING で変更前と変更後の specs を確かめ、ROLLBACK してください。

## Q7-5-19 ★★★

購入（purchase）のイベントの items の配列を展開し、注文 id・商品 id・数量・単価を表にしてください。そのうえで、その表が order_items の注文 58〜60 の明細と一致することを、EXCEPT（3-6）で確かめてください。

## Q7-5-20 ★★★

カートに追加したが購入しなかった商品を、顧客 id と商品 id の組で表示してください。カートから削除（remove_from_cart）した商品も除きます。

## Q7-5-21 ★★★

検索のイベントの filters を jsonb_each で展開し、フィルタのキーごとに、使われた回数を表示してください。filters がない検索や、空のオブジェクト（`{}`）の検索は、フィルタを使っていないものとして扱います。

## Q7-5-22 ★★★

app_events の customer_id を payload に入れていることの問題点を、列として持つ場合と比べて説明してください。そのうえで、customer_id を列として追加し、payload の値を入れて、customers への外部キーを付ける手順を、`BEGIN;` 〜 `ROLLBACK;` の中で試してください。
