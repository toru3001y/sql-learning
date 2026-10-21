# 4-7 演習問題

A5M2 の SQL エディタで、1 文ずつ実行してください。この章では、サンプルのテーブルは変更しません。各問題の最初に、次の SQL で練習用のテーブル work_members を作ってください（README の 1 節）。問題を解き終えたら、`DROP TABLE work_members;` で削除します。`BEGIN;` 〜 `ROLLBACK;` の中で試してもかまいません。

```sql
CREATE TABLE work_members (
    id         bigint PRIMARY KEY,
    name       text NOT NULL,
    prefecture text NOT NULL
);
INSERT INTO work_members (id, name, prefecture)
SELECT id, name, prefecture FROM customers;
```

## Q4-7-01 ★

work_members に、電話番号の列 phone（text）を追加してください。既存の行の phone に何が入るかを確かめてください。

## Q4-7-02 ★

work_members に、状態の列 status（text、DEFAULT 'active'）を追加してください。既存の行の status に何が入るかを確かめてください。

## Q4-7-03 ★

work_members の列 prefecture の名前を pref に変えてください。変えた後に、`SELECT prefecture FROM work_members;` を実行するとどうなるかを確かめてください。

## Q4-7-04 ★

Q4-7-01 で追加した phone の列を削除してください。

## Q4-7-05 ★

Q4-7-02 の status の DEFAULT を 'trial' に変更してから、新しい会員（id 21、名前「新規 会員」、東京都）を追加してください。既存の会員 1 と、新しい会員 21 の status を比べてください。

## Q4-7-06 ★★

work_members に、会員ランクの列 member_rank（text、NOT NULL）を追加しようとしてください。エラーになる理由を説明し、次の 2 通りで追加してください。

1. すべての会員を 'standard' にする
2. 東京都の会員は 'gold'、それ以外は 'standard' にする

## Q4-7-07 ★★

work_members の name に、UNIQUE 制約を追加しようとしてください。エラーになる理由を、work_members のデータを SELECT で調べて説明してください。

## Q4-7-08 ★★

work_members に、「都道府県は空文字列ではない」という CHECK 制約（名前は prefecture_not_empty）を追加してください。そのうえで、都道府県が空文字列の行を追加しようとして、制約が効いていることを確かめてください。

## Q4-7-09 ★★

work_members に、「id は 100 以下」という CHECK 制約（名前は id_max）を追加してください。追加できたら、次に「id は 10 以下」という CHECK 制約（名前は id_max_10）を追加しようとして、結果を確かめてください。

## Q4-7-10 ★★

order_items の制約の名前と種類を、information_schema.table_constraints で調べてください。そのうえで、work_members の主キーの制約の名前を調べ、その名前で主キーの制約を削除してください。

## Q4-7-11 ★★

work_members のテーブル名を work_people に変えて、`SELECT count(*) FROM work_people;` で確かめてください。

## Q4-7-12 ★★★

id（integer、主キー）と happened（text）の 2 列を持つテーブル work_events を作り、(1, '2026-06-01')・(2, '2026-06-15')・(3, '不明') の 3 行を追加してください。happened の型を date に変えたいのですが、'不明' の行は NULL にします。1 つの ALTER TABLE で変更してください。

## Q4-7-13 ★★★

work_members に、地域の列 region を、次の規則で値を入れた NOT NULL の列として追加してください。追加・値の設定・NOT NULL の設定を 1 つのトランザクションで行い、最後に地域ごとの会員数を確かめてください。

| prefecture | region |
|---|---|
| 東京都・神奈川県 | 関東 |
| 大阪府・京都府 | 関西 |
| それ以外 | その他 |
