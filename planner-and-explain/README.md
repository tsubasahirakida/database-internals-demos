# 第10章 プランナと EXPLAIN

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql          # 注文100万行
docker compose exec -T db psql -U postgres -d app -f - < 02-read-explain.sql   # EXPLAIN の読み方
docker compose exec -T db psql -U postgres -d app -f - < 03-scan-types.sql     # スキャンの種類と統計
docker compose exec -T db psql -U postgres -d app -f - < 04-stale-stats.sql    # 古い統計
docker compose exec -T db psql -U postgres -d app -f - < 05-extended-stats.sql # 相関のある2列
docker compose exec -T db psql -U postgres -d app -f - < 06-expression.sql     # 式で包んだ条件
docker compose exec -T db psql -U postgres -d app -f - < 07-explain-dml.sql    # UPDATE の EXPLAIN ANALYZE
```

`orders` は第6章と同じ作り方です。`ANALYZE` は行を抜き取って調べるので、見積もりの行数とコストは実行のたびに少し変わります。時間は環境で変わります。

## 片付け

```sh
docker compose down -v
```
