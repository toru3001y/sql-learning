# 0-1 解答・解説

ここに載せた実行結果は、この教材の作成環境（Docker Desktop / PostgreSQL 18.6）で実際に実行したものです。`CREATED` の経過時間やプロセス ID などは、環境によって変わります。

## Q0-1-01 ★ コンテナの起動

```powershell
docker compose up -d
docker compose ps
```

実行結果（`docker compose ps`）:

```
NAME                IMAGE         COMMAND                  SERVICE   CREATED          STATUS          PORTS
sql-learning-db-1   postgres:18   "docker-entrypoint.s…"   db        20 seconds ago   Up 18 seconds   127.0.0.1:25432->5432/tcp
```

**解説**

- `STATUS` が `Exited (1)` のときは、`docker compose logs db` で原因を確認してください。
- パスワードファイルが読めなかったときは、`superuser password is not specified` というエラーになります。本文 3 章の「ファイルを作る前に起動しないこと」を参照してください。

## Q0-1-02 ★ バージョンの記録

```powershell
docker compose exec -T db psql -U postgres -c "SELECT version();" -c "SHOW server_version;"
```

実行結果:

```
                                                      version                                                       
--------------------------------------------------------------------------------------------------------------------
 PostgreSQL 18.6 (Debian 18.6-1.pgdg13+2) on x86_64-pc-linux-gnu, compiled by gcc (Debian 14.2.0-19) 14.2.0, 64-bit
(1 row)

        server_version         
-------------------------------
 18.6 (Debian 18.6-1.pgdg13+2)
(1 row)
```

**解説**

- 作成環境では 18.6 でした。`postgres:18` はマイナーバージョンを固定していないので、pull した時期によって 18.7 以降になることがあります。
- `version()` は、ビルド環境などを含む長い文字列を返します。`SHOW server_version` のほうが、バージョンだけを見るには読みやすいです。

## Q0-1-03 ★★ 待ち受けているアドレスの確認

```powershell
Get-NetTCPConnection -LocalPort 25432 -State Listen |
  Select-Object LocalAddress, LocalPort, OwningProcess,
    @{n='Proc'; e={(Get-Process -Id $_.OwningProcess).ProcessName}}
```

実行結果:

```
LocalAddress LocalPort OwningProcess Proc
------------ --------- ------------- ----
127.0.0.1        25432         18156 com.docker.backend
```

**解説**

- 待ち受けているのは `127.0.0.1` だけです。これは `compose.yaml` の `ports` に書いた `"127.0.0.1:25432:5432"` の、先頭の IP アドレスによるものです。
- IP を省略して `"25432:5432"` と書くと、`0.0.0.0`（すべてのネットワークインターフェース）にバインドされます。その場合、同じネットワーク上の他の PC からも接続を試みられる状態になります。
- 待ち受けているプロセスは Docker Desktop の `com.docker.backend` で、PostgreSQL そのものではありません。

## Q0-1-04 ★★ データの永続化の確認

```powershell
docker compose exec -T db psql -U postgres -c "CREATE TABLE persist_check (note text);" -c "INSERT INTO persist_check VALUES ('before down');"
docker compose down
docker compose up -d
docker compose exec -T db psql -U postgres -c "SELECT * FROM persist_check;" -c "DROP TABLE persist_check;"
```

実行結果:

```
CREATE TABLE
INSERT 0 1
```

```
    note     
-------------
 before down
(1 row)

DROP TABLE
```

`docker compose logs db` には、次の行が出ます。

```
PostgreSQL Database directory appears to contain a database; Skipping initialization
```

**解説**

- `down` でコンテナは削除されますが、データは名前付きボリューム `sql-learning_pgdata` に残っています。新しいコンテナがそのボリュームをマウントし、既存のデータとして使います。
- ボリュームがあることは、`docker volume ls --filter name=sql-learning` で確認できます。

  ```
  DRIVER    VOLUME NAME
  local     sql-learning_pgdata
  ```

## Q0-1-05 ★★ 説明問題

**解答例**

1. 削除するものの違い
   - `docker compose down` が削除するのは、コンテナとネットワークです。名前付きボリュームは削除しないので、データは残ります。
   - `docker compose down -v` は、名前付きボリューム（と匿名ボリューム）も削除します。学習中に作ったデータもすべて消えます。
2. initdb.d を使わない理由
   - `/docker-entrypoint-initdb.d` のスクリプトは、データディレクトリが空の状態で起動したときにしか実行されません。
   - 学習中に「データを最初の状態に戻したい」と思っても、これを使って戻すにはボリュームを削除して初期化し直すしかありません。
   - この教材では、ボリュームを残したまま `reset.sql` でテーブルを作り直す方式を採ります（0-3）。

**根拠**

- docker compose down: https://docs.docker.com/reference/cli/docker/compose/down/
- postgres イメージの README（Initialization scripts）: https://github.com/docker-library/docs/blob/master/postgres/README.md
