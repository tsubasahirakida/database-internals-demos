# 第17章 UPSERT と RETURNING

PostgreSQL 19.0、Node.js 26.15.1、pg 8.23.1 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
npm install
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql       # テーブル
sh run-db.sh 02-check-then-insert.ts                                        # 片方がエラーになる
sh run-db.sh 03-on-conflict.ts                                              # ON CONFLICT DO NOTHING
docker compose exec -T db psql -U postgres -d app -f - < 04-returning.sql   # RETURNING（途中のエラーは正しい）
docker compose exec -T db psql -U postgres -d app -f - < 05-sequence.sql    # 番号が飛ぶ
node 06-two-sessions.ts                                                     # 2つの接続で競合させる
```

接続先のポートは、環境変数 `PGPORT` で変えられます（指定がなければ 5432）。件数は実行のたびに変わります。

`npm run build` は型の検査だけをします。

## 片付け

```sh
docker compose down -v
```
