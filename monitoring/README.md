# 第30章 運用で見るもの

PostgreSQL 19.0 と Node.js 26 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql        # 利用者1万、注文100万、明細200万
npm install
node 02-load.ts                                                              # 普段の負荷に見立てた SQL
docker compose exec -T db psql -U postgres -d app -f - < 03-top-queries.sql  # 合計時間の順と、回数の順
sh 04-idle-and-wait.sh                                                       # 放置されたトランザクションと、ロック待ち
node 05-timeouts.ts                                                          # statement_timeout と idle_in_transaction_session_timeout
node 06-connections.ts                                                       # max_connections まで開く（手元のコンテナだけで実行する）
docker compose exec -T db psql -U postgres -d app -f - < 07-role-timeouts.sql # ロールごとの上限
docker compose exec -T db psql -U postgres -d app -f - < 08-tables.sql       # 古い行、順次読み、使われていないインデックス
```

型の確認は `npm run build` です。時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
