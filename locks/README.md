# 第14章 ロック

PostgreSQL 19.0 と Node.js 26 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql
sh 02-buy-without-guard.sh      # 守りなし。在庫1の商品が2つ売れる
sh 03-buy-one-statement.sh      # 1文にまとめる
sh 04-buy-for-update.sh         # FOR UPDATE。誰が誰を待っているかも見る
sh 05-buy-version.sh            # 版の列（楽観ロック）
sh 06-check-constraint.sh       # CHECK 制約（エラーになるのが正しい）
sh 07-deadlock.sh               # デッドロックと、順番をそろえる直し方
sh 08-timeout-nowait.sh         # NOWAIT と lock_timeout（エラーになるのが正しい）
sh 09-skip-locked.sh            # SKIP LOCKED
sh 10-missing-row.sh            # まだない行はロックできない
sh 11-foreign-key.sh            # FOR UPDATE と FOR NO KEY UPDATE
sh 12-advisory.sh               # アドバイザリロック
npm install
sh run-db.sh 13-for-update.ts   # 第1章の「読んでから書く」に FOR UPDATE を足す
sh run-db.sh 14-version.ts      # 版の列と、やり直し
sh 15-on-call-for-update.sh     # 第13章の当直の例を FOR UPDATE で守る
```

- すべて `*.sh` は、2つの `psql`（セッション A と B）を開いて順に SQL を送ります。手で試すときは、ターミナルを2つ開いて `docker compose exec db psql -U postgres -d app` を実行し、`\set VERBOSITY verbose` を打つと SQLSTATE が出ます
- 型の確認は `npm run build` です。衝突の回数は実行のたびに変わります

## 片付け

```sh
docker compose down -v
```
