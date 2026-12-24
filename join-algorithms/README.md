# 第11章 結合の3つの方法

PostgreSQL 19.0 と Node.js 26 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql             # 利用者1万、注文100万、明細200万
docker compose exec -T db psql -U postgres -d app -f - < 02-three-joins.sql       # 3種類の結合
docker compose exec -T db psql -U postgres -d app -f - < 03-foreign-key-index.sql # 外部キーの列のインデックス
docker compose exec -T db psql -U postgres -d app -f - < 04-work-mem.sql          # work_mem と一時ファイル
docker compose exec -T db psql -U postgres -d app -f - < 05-join-100.sql          # アプリの JOIN の計画
npm install
node 06-n-plus-one.ts                                                             # N+1 と JOIN と ANY
```

型の確認は `npm run build` です。時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
