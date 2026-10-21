# 4-6 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。サンプルのテーブルを変更する問題は、`BEGIN;` 〜 `ROLLBACK;` の中で実行してください。自分で作るテーブルは `work_` で始め、最後に DROP TABLE で削除してください。

在庫の取り込みの問題では、次のテーブルを使います（各問題の最初に作ってください）。

```sql
CREATE TABLE work_stock (
    product_id integer PRIMARY KEY,
    stock      integer NOT NULL
);
INSERT INTO work_stock VALUES (1, 10), (2, 20);
```

## Q4-6-01 ★

months に 2026-06-01 と 2026-07-01 を、1 つの INSERT で追加してください。2026-06-01 は既にあるので、`ON CONFLICT DO NOTHING` を使って、エラーにならないようにします。追加された行数を確かめてください。

## Q4-6-02 ★

Q4-6-01 の INSERT から `ON CONFLICT DO NOTHING` を外して実行し、結果を確かめてください。2026-07-01 は追加されたかどうかも確かめてください。

## Q4-6-03 ★

work_stock に、次の取り込みデータを反映してください。既にある商品は在庫を上書きし、ない商品は追加します。

| product_id | stock |
|---|---|
| 2 | 25 |
| 3 | 30 |

## Q4-6-04 ★

Q4-6-03 の取り込みを、同じトランザクションの中で 2 回続けて実行し、1 回目と 2 回目の後の work_stock が同じになることを確かめてください。

## Q4-6-05 ★

stores に店舗名「渋谷店」（都道府県は東京都、開店日は 2018-04-01）を追加しようとしてください。店舗名は UNIQUE なので、`ON CONFLICT DO NOTHING` を付けます。RETURNING で name を受け取り、何が返るかを確かめてください。

## Q4-6-06 ★★

取り込みデータの在庫数を「入荷数」とみなして、既にある商品は在庫に加算する UPSERT を書いてください（商品 2 に 5 個、商品 3 に 30 個）。そのうえで、この UPSERT を 2 回実行するとどうなるかを確かめ、Q4-6-04 との違いを説明してください。

## Q4-6-07 ★★

work_stock に、取り込みデータ (1, 10)・(2, 25) を反映してください。ただし、在庫数が変わる商品だけを更新します。何行が更新されたかを確かめてください。

## Q4-6-08 ★★

id（integer）と name（text）の 2 列を持ち、制約のないテーブル work_items を作り、`ON CONFLICT (id) DO NOTHING` 付きで 1 行を追加してください。結果を確かめ、その理由を説明してください。

## Q4-6-09 ★★

主キーの制約に `work_stock_pk` という名前を付けて work_stock を作り、`ON CONFLICT ON CONSTRAINT work_stock_pk` を使って、Q4-6-03 と同じ取り込みをしてください。

## Q4-6-10 ★★

Q4-6-03 の UPSERT から、衝突の対象 `(product_id)` を外して実行してください。結果を確かめ、その理由を説明してください。

## Q4-6-11 ★★

Q4-6-03 の UPSERT に `RETURNING product_id, old.stock, new.stock` を付けて実行し、追加された行と更新された行を、old の値で見分けてください（PostgreSQL 18）。

## Q4-6-12 ★★★

取り込みデータに、同じ商品が 2 回含まれていたとします。次の UPSERT を実行して結果を確かめ、エラーになる理由を説明してください。そのうえで、同じ商品は後の行（在庫 40）を採用して取り込めるように直してください。

```sql
INSERT INTO work_stock (product_id, stock)
VALUES (2, 25), (2, 40)
ON CONFLICT (product_id) DO UPDATE SET stock = EXCLUDED.stock;
```

## Q4-6-13 ★★★

id（bigint、`GENERATED ALWAYS AS IDENTITY`、主キー）と code（text、UNIQUE）の 2 列を持つテーブル work_codes を作り、次の順に実行してください。最後の行の id が 3 になる理由を説明してください。

1. code 'A' の行を追加する
2. code 'A' の行を、`ON CONFLICT DO NOTHING` 付きで追加する（衝突して追加されない）
3. code 'B' の行を追加する
4. work_codes を表示する
