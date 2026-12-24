# 第12章 MVCC と VACUUM

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql        # 2行の products
docker compose exec -T db psql -U postgres -d app -f - < 02-versions.sql     # xmin、xmax、ページの中身
docker compose exec -T db psql -U postgres -d app -f - < 03-vacuum-page.sql  # VACUUM の後のページ
sh 04-read-while-writing.sh                                                  # 書いている最中の行を読む（2セッション）
docker compose exec -T db psql -U postgres -d app -f - < 05-bloat.sql        # 100万行の全行 UPDATE と大きさ
sh 06-long-transaction.sh                                                    # 開いたままのトランザクションと VACUUM
sh 07-autovacuum-stats.sh                                                    # autovacuum と統計（1〜2分）
docker compose exec -T db psql -U postgres -d app -f - < 08-idle-timeout.sql # タイムアウトで切られる（エラーになるのが正しい）
docker compose exec -T db psql -U postgres -d app -f - < 09-xmax.sql         # xmax が 0 でなくても消えていない例（01 の後ならいつでも）
```

`sessions.sh` は、2つの `psql` を開いたままにして順に SQL を送る補助です。手で試すときは、ターミナルを2つ開いて `docker compose exec db psql -U postgres -d app` を実行します。

## 片付け

```sh
docker compose down -v
```
