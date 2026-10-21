# 0-1 公式イメージで PostgreSQL 18 のコンテナを起動する

## 学習目標

- `compose.yaml` の各項目が何をしているかを説明できる
- Docker Compose で PostgreSQL 18 のコンテナを起動し、バージョンを確認できる
- コンテナを作り直してもデータが残ること、残らなくなる操作は何かを説明できる

## 1. 全体の構成

```
Windows
├─ A5:SQL Mk-2 ──→ 127.0.0.1:25432 ──┐
│                                      │ Docker Desktop がコンテナへ転送
│                                      ▼
│                   ┌─ コンテナ sql-learning-db-1（postgres:18）─┐
│                   │  PostgreSQL 18 : 5432                      │
│                   │  データ → 名前付きボリューム sql-learning_pgdata │
│                   └────────────────────────────────────────────┘
│
└─ PostgreSQL 17.5（Windows に直接インストール済み。学習では使わない）: 5432
```

- Windows 側には、学習とは関係のない PostgreSQL 17.5 が 5432 番で動いている
- 学習用の PostgreSQL 18 は、ホストの **25432** 番に公開する。接続先を取り違えないため、ポート番号で区別する
- 学習中に SQL を書くのは A5:SQL Mk-2（以下 A5M2）。コンテナ内の psql を使うのは Phase 0 だけ

## 2. ホストポート 25432 が空いているか確認する

コンテナを起動する前に、PowerShell で 25432 番が使われていないことを確認します。

```powershell
Get-NetTCPConnection -LocalPort 25432 -ErrorAction SilentlyContinue
```

何も表示されなければ空いています。何か表示された場合は、別のプロセスが使っているので、`compose.yaml` のホスト側のポート番号を変えてください。

> **注意: ほかの Docker プロジェクトとのポートの取り合い**
> この確認でわかるのは、確認した時点で使われているかどうかだけです。ほかのプロジェクトの `compose.yaml` に同じポートが書かれていると、そのコンテナが起動している間は、そちらがポートを使います。
> 作成環境では、学習用のコンテナが止まっている間に、別のプロジェクトのコンテナが 15432 番を使っていました。そのため、A5M2 からの接続がそちらの PostgreSQL に届き、`password authentication failed for user "learner"` という認証エラーになりました。この教材が 25432 番を使っているのは、このためです。
> パスワードが合っているはずなのに認証エラーになるときは、接続先が学習用のコンテナかどうかを先に疑ってください。

## 3. パスワードファイルを作る

スーパーユーザー `postgres` のパスワードは、`compose.yaml` にも環境変数にも直接書きません。ファイルに書いて、Compose の secrets 機能でコンテナへ渡します。

1. プロジェクト直下に `secrets` フォルダを作る
2. テキストエディタで `secrets\postgres_password.txt` を作り、パスワードを 1 行だけ書く
3. 次の 2 点に注意して保存する
   - **最後に改行を入れない**（入れる場合は LF にする）
   - **文字コードは UTF-8（BOM なし）にする**

`secrets/` は `.gitignore` で Git の管理対象から外してあります。フォルダ名を打ち間違えると除外されないので、名前を確認してください。

### 改行と BOM に注意する理由

イメージの起動スクリプト（docker-entrypoint.sh）は、`*_FILE` で指定されたファイルを次のように読み込みます。

```bash
val="$(< "${!fileVar}")"
```

この読み込み方で末尾の改行と BOM がどう扱われるかを、コンテナ内の bash（5.2.37）で確かめた結果が次のとおりです（`od -c` で読み込んだ値のバイト列を表示）。

| ファイルの中身 | 読み込んだ値 |
|---|---|
| `ab` + LF | `a b`（LF は取り除かれる） |
| `ab` + CR LF | `a b \r`（**CR が値に残る**） |
| BOM + `ab` | `357 273 277 a b`（**BOM が値に残る**） |

Windows で改行コードが CR LF のまま最後に改行を入れたり、BOM 付きで保存したりすると、見た目とは違う文字列がパスワードとして設定されます。その場合、A5M2 から接続するときに「パスワードが違う」と言われます。

### ファイルを作る前に起動しないこと

パスワードファイルがない状態で `docker compose up` を実行すると、`secret file ... does not exist` という警告が出ます。そのうえで、Docker Desktop が `secrets\postgres_password.txt` という名前の**空のフォルダ**をホスト側に作ります（この教材の作成中に実際に起きました）。

こうなった場合は、次の順で直します。

1. 空のフォルダを削除する
2. 正しいファイルを作る
3. `docker compose up -d --force-recreate` で、コンテナを作り直す

`--force-recreate` が必要なのは、失敗したときのマウント設定がコンテナに残っていて、ファイルを作り直しただけでは起動できないためです。

## 4. compose.yaml の各項目

```yaml
name: sql-learning

services:
  db:
    image: postgres:18
    ports:
      - "127.0.0.1:25432:5432"
    environment:
      POSTGRES_PASSWORD_FILE: /run/secrets/postgres_password
    secrets:
      - postgres_password
    volumes:
      - pgdata:/var/lib/postgresql
      - ./sql:/sql:ro

secrets:
  postgres_password:
    file: ./secrets/postgres_password.txt

volumes:
  pgdata:
```

| 項目 | 意味 |
|---|---|
| `name: sql-learning` | Compose のプロジェクト名。コンテナ名 `sql-learning-db-1` やボリューム名 `sql-learning_pgdata` の接頭辞になる |
| `image: postgres:18` | Docker 公式イメージの 18 系。マイナーバージョンは固定しない（実際のバージョンは後で `SELECT version()` で確認する） |
| `ports` | `ホスト側IP:ホスト側ポート:コンテナ側ポート`。IP を省略すると `0.0.0.0`（すべてのネットワークインターフェース）にバインドされるので、`127.0.0.1` を付けて、この PC の中からだけ接続できるようにする |
| `POSTGRES_PASSWORD_FILE` | スーパーユーザーのパスワードを、指定したファイルから読み込ませる。`_FILE` 版に対応しているのは `POSTGRES_INITDB_ARGS` / `POSTGRES_PASSWORD` / `POSTGRES_USER` / `POSTGRES_DB` の 4 つ |
| `secrets`（サービス側） | 下で定義した secret をこのサービスに渡す。コンテナ内では `/run/secrets/<secret名>` に読み取り専用でマウントされる |
| `secrets`（トップレベル） | `file:` に書いたファイルの内容から secret を作る |
| `pgdata:/var/lib/postgresql` | DB のデータを名前付きボリュームに保存する。PostgreSQL 18 以降のイメージでは、ボリュームの位置が `/var/lib/postgresql` に変わった（データ自体は `/var/lib/postgresql/18/docker`） |
| `./sql:/sql:ro` | 教材の SQL ファイル（`schema.sql` など）を、コンテナ内の `/sql` に読み取り専用（`ro`）で見せる。0-3 で使う |

`POSTGRES_USER` と `POSTGRES_DB` は指定していません。起動スクリプトには `file_env 'POSTGRES_USER' 'postgres'` と `file_env 'POSTGRES_DB' "$POSTGRES_USER"` とあり、どちらも省略すると `postgres` になります。

## 5. 起動と状態の確認

プロジェクト直下（`compose.yaml` がある場所）で実行します。

```powershell
docker compose up -d
docker compose ps
```

実行結果（`docker compose ps`）:

```
NAME                IMAGE         COMMAND                  SERVICE   CREATED          STATUS          PORTS
sql-learning-db-1   postgres:18   "docker-entrypoint.s…"   db        20 seconds ago   Up 18 seconds   127.0.0.1:25432->5432/tcp
```

`STATUS` が `Up`、`PORTS` が `127.0.0.1:25432->5432/tcp` になっていれば起動しています。

`STATUS` が `Exited` のときは、ログで原因を確認します。

```powershell
docker compose logs db
```

パスワードファイルが読めなかった場合は、次のようなエラーが出ます。

```
Error: Database is uninitialized and superuser password is not specified.
```

### 127.0.0.1 だけで待ち受けているか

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

- 待ち受けているのは `127.0.0.1` だけ
- 待ち受けているプロセスは PostgreSQL ではなく Docker Desktop の `com.docker.backend`。ここで受けた接続がコンテナへ転送される
- `OwningProcess`（プロセス ID）は環境ごとに違う

## 6. バージョンを確認する

コンテナの中の psql で、SQL を 1 文だけ実行します。`-T` は、対話しない 1 回きりの実行で付けるオプションです（psql の使い方と合わせて、0-2 で扱います）。

```powershell
docker compose exec -T db psql -U postgres -c "SELECT version();"
```

実行結果:

```
                                                      version                                                       
--------------------------------------------------------------------------------------------------------------------
 PostgreSQL 18.6 (Debian 18.6-1.pgdg13+2) on x86_64-pc-linux-gnu, compiled by gcc (Debian 14.2.0-19) 14.2.0, 64-bit
(1 row)
```

この教材は **PostgreSQL 18.6** で動作を確認しています（2026-09-25 時点）。`postgres:18` はマイナーバージョンを固定していないので、イメージを pull し直すと、新しいマイナーバージョンに変わることがあります。

## 7. データが残ることを確認する

コンテナを削除しても、データはボリュームに残ります。

```powershell
# 確認用のテーブルを作る
docker compose exec -T db psql -U postgres -c "CREATE TABLE persist_check (note text);" -c "INSERT INTO persist_check VALUES ('before down');"

# コンテナとネットワークを削除して、作り直す
docker compose down
docker compose up -d

# テーブルが残っているか確認し、後片付けする
docker compose exec -T db psql -U postgres -c "SELECT * FROM persist_check;" -c "DROP TABLE persist_check;"
```

実行結果（最後のコマンド）:

```
    note     
-------------
 before down
(1 row)

DROP TABLE
```

`docker compose down` が削除するのは、コンテナとネットワークです。名前付きボリュームは、既定では削除されません。

作り直した後のログには、次の行が出ます。既存のデータを見つけて、初期化を飛ばしたことを示しています。

```
PostgreSQL Database directory appears to contain a database; Skipping initialization
```

### ボリュームごと消える操作

`docker compose down -v`（`--volumes`）を実行すると、名前付きボリュームも削除されます。**学習中に作ったデータもすべて消える**ので、意図せずに実行しないでください。

## 8. 初期化スクリプト（/docker-entrypoint-initdb.d）について

公式イメージには、`/docker-entrypoint-initdb.d` に `*.sql` や `*.sh` を置いておくと初回起動時に実行する仕組みがあります。ただし、これが動くのはデータディレクトリが空のときだけです。

> scripts in `/docker-entrypoint-initdb.d` are only run if you start the container with a data directory that is empty

パスワードなどの環境変数も同じで、効くのは初回だけです。

> the Docker specific variables will only have an effect if you start the container with a data directory that is empty; any pre-existing database will be left untouched on container startup.

つまり、**起動した後でパスワードファイルを書き換えても、パスワードは変わりません**。

この教材では initdb.d を使いません。学習中に「データを最初の状態に戻したい」ときの手段にならないからです（戻すにはボリュームを削除する必要があります）。代わりに、0-3 で `reset.sql` を使って、テーブルを作り直す方式を採ります。

## まとめ

- 学習用の PostgreSQL 18 は、`127.0.0.1:25432` に公開する。Windows の PostgreSQL 17.5（5432）とはポート番号で区別する
- パスワードはファイルに書き、secrets で渡す。最後の改行（CR LF）と BOM は、パスワードの一部として読み込まれる
- データは名前付きボリュームに残る。`down` では消えず、`down -v` では消える
- イメージの環境変数と initdb.d が効くのは、データディレクトリが空の初回起動だけ

## 参照した公式ドキュメント

- postgres イメージの README（PGDATA とボリュームの位置、`_FILE` 変数、initdb.d、環境変数が効く条件）
  https://github.com/docker-library/docs/blob/master/postgres/README.md
- postgres イメージの起動スクリプト（`file_env` の読み込み方、`POSTGRES_USER` の既定値）
  https://github.com/docker-library/postgres/blob/master/18/trixie/docker-entrypoint.sh
- Compose file reference: services（ports の記法、volumes の `ro`、secrets 属性）
  https://docs.docker.com/reference/compose-file/services/
- Compose file reference: secrets（トップレベルの `secrets` と `file`）
  https://docs.docker.com/reference/compose-file/secrets/
- docker compose down（既定で削除されるもの、`-v`）
  https://docs.docker.com/reference/cli/docker/compose/down/

改行・BOM の扱い、ファイルがないときにフォルダが作られる現象、`com.docker.backend` での待ち受けは、どれもこの教材の作成環境（Docker Desktop、Docker 29.8.0、Compose v5.5.1）での実行結果です。
