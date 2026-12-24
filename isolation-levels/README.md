# 第13章 分離レベル

PostgreSQL 19.0 と Node.js 26 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql
sh 02-read-twice.sh            # 同じトランザクションの2回の SELECT（2セッション）
sh 03-read-then-write.sh       # 読んでから書く。Read Committed と Repeatable Read
npm install
sh run-db.sh 04-read-then-write-rr.ts   # Repeatable Read で実行（片方がエラーで止まるのが正しい）
sh run-db.sh 05-retry-counter.ts        # やり直しを入れる
sh run-db.sh 06-atomic-rr.ts            # 1文の UPDATE も Repeatable Read では失敗する
sh 07-write-skew.sh            # 当直の例（2セッション）
node 08-leave-on-call.ts       # 当直の例を、やり直し付きで
```

- `retry.ts` は、SQLSTATE 40001 と 40P01 のときにトランザクションをやり直す関数です
- `sessions.sh` は、2つの `psql` を開いたままにして順に SQL を送る補助です。手で試すときは、ターミナルを2つ開いて `docker compose exec db psql -U postgres -d app` を実行し、`\set VERBOSITY verbose` を打つと SQLSTATE が出ます
- 型の確認は `npm run build` です。失敗の回数は実行のたびに変わります

## 片付け

```sh
docker compose down -v
```
