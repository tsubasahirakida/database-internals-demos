# 第20章 型の選び方

PostgreSQL 19.0、Node.js 26、pg 8.23.1 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-datetime.sql        # timestamptz と timestamp
docker compose exec -T db psql -U postgres -d app -f - < 02-text.sql            # text、varchar(n)、char(n)
docker compose exec -T db psql -U postgres -d app -f - < 03-numbers.sql         # float と numeric
docker compose exec -T db psql -U postgres -d app -f - < 04-enum.sql            # enum 型
docker compose exec -T db psql -U postgres -d app -f - < 05-jsonb-estimate.sql  # JSONB の見積もり
docker compose exec -T db psql -U postgres -d app -f - < 06-jsonb-update.sql    # JSONB の更新と WAL
npm install
TZ=Asia/Tokyo node 07-pg-types.ts
TZ=Asia/Tokyo node 08-pg-timestamp.ts
TZ=UTC node 08-pg-timestamp.ts
docker compose exec -T db psql -U postgres -d app -f - < 09-jsonb-set-null.sql  # jsonb_set と NULL
```

WAL の内訳は、`06-jsonb-update.sql` が出す `from_lsn` と `to_lsn` を使って、直後に次のように調べます（ファイル名は LSN に合わせて変わります）。

```sh
docker compose exec -T -w /var/lib/postgresql/19/docker/pg_wal db \
  pg_waldump --stats=record -s <from_lsn> -e <to_lsn> 000000010000000000000002 000000010000000000000003
```

`02-text.sql`、`03-numbers.sql`、`04-enum.sql` は、エラーになる文をわざと含みます。
各 SQL ファイルはテーブルを作るので、やり直すときは `docker compose down -v` から始めます。
WAL の量は環境や実行のたびに少し変わります。

## 片付け

```sh
docker compose down -v
```
