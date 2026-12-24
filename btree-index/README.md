# 第5章 B-tree

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql          # 注文100万行
docker compose exec -T db psql -U postgres -d app -f - < 02-before-after.sql   # インデックスの前後
docker compose exec -T db psql -U postgres -d app -f - < 03-inside.sql         # 根から葉までたどる
docker compose exec -T db psql -U postgres -d app -f - < 04-size-and-order.sql # 大きさ、範囲、並び順
docker compose exec -T db psql -U postgres -d app -f - < 05-many-rows.sql      # 多くの行に当たる条件
```

`02-before-after.sql` はインデックスを作るので、やり直すときは `01-setup.sql` から実行します。時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
