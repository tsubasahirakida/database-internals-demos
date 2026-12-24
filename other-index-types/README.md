# 第9章 B-tree 以外のインデックス

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql  # 注文、商品、予約、地点
docker compose exec -T db psql -U postgres -d app -f - < 02-gin.sql    # JSONB と配列の GIN
docker compose exec -T db psql -U postgres -d app -f - < 03-trgm.sql   # pg_trgm の中間一致
docker compose exec -T db psql -U postgres -d app -f - < 04-gist.sql   # 範囲の重なりと近傍
docker compose exec -T db psql -U postgres -d app -f - < 05-brin.sql   # BRIN と並び順
docker compose exec -T db psql -U postgres -d app -f - < 06-sizes.sql  # 大きさの比較
sh 07-write-cost.sh                                                    # items への INSERT
sh 08-write-cost-range.sh                                              # bookings への INSERT
docker compose exec -T db psql -U postgres -d app -f - < 09-brin-unsummarized.sql # 要約されていない範囲
```

`07-write-cost.sh` は `01-setup.sql` の後に実行します（`pg_trgm` は自分で作ります）。時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
