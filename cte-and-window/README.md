# 第16章 CTE とウィンドウ関数

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql           # 注文100万行と小さなテーブル
docker compose exec -T db psql -U postgres -d app -f - < 02-cte.sql             # CTE の畳み込みと MATERIALIZED
docker compose exec -T db psql -U postgres -d app -f - < 03-top-n.sql           # ウィンドウ関数（途中のエラーは正しい）
docker compose exec -T db psql -U postgres -d app -f - < 04-latest-per-user.sql # DISTINCT ON と LATERAL
docker compose exec -T db psql -U postgres -d app -f - < 05-running-total.sql   # 累計、lag、last_value
docker compose exec -T db psql -U postgres -d app -f - < 06-recursive.sql       # 再帰 CTE（途中のエラーは正しい）
```

時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
