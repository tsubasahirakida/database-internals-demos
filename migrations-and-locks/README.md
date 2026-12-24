# 第28章 マイグレーションとロック

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql            # 注文100万行
sh 02-lock-queue.sh                                                              # ALTER TABLE の後ろに SELECT が並ぶ
sh 03-lock-timeout.sh                                                            # lock_timeout を付ける
docker compose exec -T db psql -U postgres -d app -f - < 04-lock-and-rewrite.sql # 操作ごとのロックと書き直し
sh 05-create-index.sh                                                            # CREATE INDEX と CONCURRENTLY
sh 06-invalid-index.sh                                                           # INVALID なインデックス
docker compose exec -T db psql -U postgres -d app -f - < 07-not-valid.sql        # NOT VALID と VALIDATE（エラーは意図したもの）
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql            # 作り直す
sh 08-backfill.sh                                                                # 小分けのバックフィル
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql            # 作り直す
docker compose exec -T db psql -U postgres -d app -f - < 09-alter-type-using.sql # USING で型を変える（書き直し）
```

`sessions.sh` は、複数の psql を決まった順で動かす補助です。`locks.sql` は、ロックを持つ・待つセッションの一覧です。時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
