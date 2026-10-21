# 0-1 確認課題

コマンドは PowerShell で、プロジェクト直下（`compose.yaml` がある場所）で実行してください。

## Q0-1-01 ★ コンテナの起動

`docker compose up -d` でコンテナを起動し、`docker compose ps` で次の 2 点を確認してください。

- `STATUS` が `Up` になっている
- `PORTS` が `127.0.0.1:25432->5432/tcp` になっている

## Q0-1-02 ★ バージョンの記録

コンテナ内の psql で `SELECT version();` と `SHOW server_version;` を実行し、動いている PostgreSQL のバージョン（例: 18.x）を記録してください。

## Q0-1-03 ★★ 待ち受けているアドレスの確認

PowerShell で、ホストの 25432 番がどのアドレスで待ち受けているかを調べてください。あわせて、それが `compose.yaml` のどの記述によるものかを説明してください。

## Q0-1-04 ★★ データの永続化の確認

本文の 7 章の手順に沿って、次の順で操作し、`docker compose down` でコンテナを削除した後もテーブルとデータが残っていることを確認してください。最後に、確認用のテーブルは削除してください。

1. 確認用のテーブルを作って、1 行入れる
2. `docker compose down`
3. `docker compose up -d`
4. テーブルの中身を確認する

## Q0-1-05 ★★ 説明問題

次の 2 つに答えてください。

1. `docker compose down` と `docker compose down -v` は、削除するものがどう違うか
2. サンプルデータを投入する SQL を `/docker-entrypoint-initdb.d` に置く方式を、この教材が採らない理由
