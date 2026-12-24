# 第8章 インデックスが使われないとき

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql        # 注文100万行と利用者10万人
docker compose exec -T db psql -U postgres -d app -f - < 02-wrapped.sql      # 列を変換する
docker compose exec -T db psql -U postgres -d app -f - < 03-types.sql        # 型が合わない
docker compose exec -T db psql -U postgres -d app -f - < 04-like.sql         # LIKE
docker compose exec -T db psql -U postgres -d app -f - < 05-or-and-small.sql # OR と小さいテーブル
sh 06-write-cost.sh                                                          # インデックスの本数と INSERT
docker compose exec -T db psql -U postgres -d app -f - < 07-hot.sql          # HOT 更新
docker compose exec -T db psql -U postgres -d app -f - < 08-unused.sql       # 使われていないインデックス
sh 09-stats-after-kill.sh                                                    # 強制終了の後の統計
```

`02-wrapped.sql` が作る `orders_created_at_idx` は残し、`08-unused.sql` の一覧に出ます。`06-write-cost.sh` は作業用のテーブル `w` を作って消します。時間は環境や実行のたびに変わります。

`08-unused.sql` は `pg_stat_reset()` で、このデータベースの統計を 0 に戻します。本番のデータベースでは実行しないでください。

## 片付け

```sh
docker compose down -v
```
