# 0-3 確認課題

コマンドは PowerShell で、プロジェクト直下で実行してください。Q0-3-02 以降は、learner で shop に接続して実行します。

## Q0-3-01 ★ ロールの属性と DB の設定

1. `\du` を実行し、learner がスーパーユーザーではないことを確認してください。`postgres` の表示と比べて、learner に何が付いていないかも答えてください。
2. learner で shop に接続し、`\drds` と `SHOW TimeZone;` を実行して、タイムゾーンが `Asia/Tokyo` になっていることを確認してください。

## Q0-3-02 ★ 件数の確認

learner で shop に接続し、5 つのテーブル（customers / categories / products / orders / order_items）それぞれの行数を `count(*)` で確認してください。

期待する件数は次のとおりです。

| テーブル | 件数 |
|---|---|
| customers | 20 |
| categories | 10 |
| products | 30 |
| orders | 60 |
| order_items | 146 |

## Q0-3-03 ★★ 権限がない操作

learner で shop に接続し、次の 2 つを実行してください。どちらもエラーになることを確認し、エラーになる理由を、learner の属性と結び付けて説明してください。

```sql
CREATE DATABASE test_db;
CREATE ROLE test_role;
```

## Q0-3-04 ★★ reset.sql による復元

1. learner で、customers の id が 1 の行の name を `'変更テスト'` に更新し、更新されたことを確認する
2. `reset.sql` を実行する
3. id が 1 の行の name が元に戻っていることを確認する

## Q0-3-05 ★★ テーブル定義を読む

`\d orders` を実行し、出力から次の 4 点を読み取ってください。

1. 主キー
2. status 列に入れられる値
3. orders が参照している（外部キーを持っている）テーブル
4. orders を参照している（orders に外部キーを向けている）テーブル
