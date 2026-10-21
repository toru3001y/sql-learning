# 0-4 確認課題

A5M2 から、`【学習】PG18-Docker shop (25432)` の接続（learner）で実行してください。psql を使う手順では、PowerShell からコンテナ内の psql を使います。

どの課題も、**結果（画面の表示や、エラーになったかどうか）を記録してください**。記録は、README の「5. 実機確認の記録」に反映します。

## Q0-4-01 ★ 接続の確認

1. A5M2 のバージョン（ヘルプ → バージョン情報 などで確認）を記録する
2. 本文 1 節の設定値で接続を登録し、接続ダイアログの各項目の表記を記録する
3. 接続して、次の SQL を実行する

   ```sql
   SELECT version(), current_user, current_database(), inet_client_addr();
   ```

   `version` が PostgreSQL 18.x、`current_user` が learner、`current_database` が shop になっていることを確認し、`inet_client_addr` の値を記録する
4. 続けて次の SQL を実行し、`TimeZone` と日時の表示を記録する

   ```sql
   SHOW TimeZone;
   SELECT id, ordered_at FROM orders WHERE id IN (25, 43) ORDER BY id;
   ```

   `TimeZone` が `Asia/Tokyo`、id 25 の ordered_at が 2025-10-01 00:15（日本時間）と表示されれば、0-3 の設定が A5M2 のセッションにも効いている
5. いったん切断し、**わざと間違ったパスワード**で接続して、拒否されることを確認する（エラーメッセージを記録する）

## Q0-4-02 ★ カーソル位置の 1 文だけを実行する

SQL エディタに次の 3 文を並べて書き、2 文目の行にキャレット（カーソル）を置いて、`Ctrl+Enter` で実行してください。2 文目の結果だけが表示されることを確認してください。

```sql
SELECT 1 AS first;
SELECT 2 AS second;
SELECT 3 AS third;
```

## Q0-4-03 ★ NULL と空文字列

次の SQL を実行し、`a`（NULL）と `b`（空文字列）が A5M2 でそれぞれどう表示されるかを記録してください。見た目で区別できるかどうかも答えてください。

```sql
SELECT NULL AS a, '' AS b;
```

## Q0-4-04 ★★ 自動でコミットされるか

1. A5M2 で、次の UPDATE を実行する（ほかには何もしない）

   ```sql
   UPDATE customers SET name = 'A5M2テスト' WHERE id = 1;
   ```

2. A5M2 のトランザクションの状態の表示（ツールバーのアイコンなど）に変化があるかを記録する
3. A5M2 はそのままにして、PowerShell から psql（別のセッション）で次を実行し、変更が見えるかを確認する

   ```powershell
   docker compose exec -T db psql -U learner -d shop -c "SELECT id, name FROM customers WHERE id = 1;"
   ```

4. 変更が見えたかどうかから、A5M2 が UPDATE を自動でコミットしたかどうかを判断する
5. 最後に、`reset.sql` でデータを元に戻す

   ```powershell
   docker compose exec -T db psql -U learner -d shop -f /sql/reset.sql
   ```

   A5M2 側で、customers を更新した未コミットのトランザクションが残っていると、reset.sql の `DROP TABLE` が、そのトランザクションが終わるまで待たされます。reset.sql が終わらないときは、先に A5M2 でロールバックするか切断してください。

   この待ちは、作成環境で確かめています。別のセッションで未コミットの UPDATE を残したまま、`lock_timeout=2s` を付けて reset.sql を実行すると、`ERROR:  canceling statement due to lock timeout` で止まりました。

## Q0-4-05 ★★ BEGIN と ROLLBACK

1. A5M2 の SQL エディタで、次の 3 文を **1 文ずつ**（キャレット位置の実行で）順に実行する。2 文目を実行した後、ROLLBACK を実行する前に、Q0-4-04 の 3 と同じ psql のコマンドで、別のセッションから変更が見えるかを確認する

   ```sql
   BEGIN;
   UPDATE customers SET name = 'ロールバックテスト' WHERE id = 1;
   ROLLBACK;
   ```

2. ROLLBACK の後、A5M2 で次を実行し、name が `山田 太郎` に戻っているかを確認する

   ```sql
   SELECT id, name FROM customers WHERE id = 1;
   ```

3. 結果にかかわらず、最後に `reset.sql` でデータを元に戻す

記録すること:

- BEGIN を実行したときに、A5M2 の表示やメッセージが変わったか
- 2 文目の後、別のセッションから変更が見えたか
- ROLLBACK の後に、値が元に戻ったか
