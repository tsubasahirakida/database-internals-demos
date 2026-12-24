# 第22章 制約と正規化

PostgreSQL 19.0、Node.js 26、pg 8.23.1 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-shop.sql          # 制約を付けた4テーブル
docker compose exec -T db psql -U postgres -d app -f - < 02-foreign-key.sql   # 外部キーと ON DELETE
docker compose exec -T db psql -U postgres -d app -f - < 03-reservations.sql  # 重なりを禁じる EXCLUDE
npm install
node 04-errors.ts                                                             # 01 と 03 の後に実行する
docker compose exec -T db psql -U postgres -d app -f - < 05-normalize.sql     # 01 の後に実行する
docker compose exec -T db psql -U postgres -d app -f - < 06-soft-delete.sql   # 論理削除
```

SQL の多くは、エラーになる文をわざと含みます。
`02-foreign-key.sql`、`04-errors.ts`、`05-normalize.sql` はデータを足すので、やり直すときは `docker compose down -v` から始めます。

## 片付け

```sh
docker compose down -v
```
