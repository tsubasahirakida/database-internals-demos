# 第15章 SQL でつまずく所

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql          # ショップのテーブル
docker compose exec -T db psql -U postgres -d app -f - < 02-null.sql           # NULL と三値論理
docker compose exec -T db psql -U postgres -d app -f - < 03-not-in.sql         # NOT IN と NOT EXISTS
docker compose exec -T db psql -U postgres -d app -f - < 04-join-aggregate.sql # JOIN で行が増える
docker compose exec -T db psql -U postgres -d app -f - < 05-count.sql          # COUNT、SUM、ON と WHERE
docker compose exec -T db psql -U postgres -d app -f - < 06-order.sql          # ORDER BY なし、NULL の位置
docker compose exec -T db psql -U postgres -d app -f - < 07-limit.sql          # 同じ値と LIMIT
docker compose exec -T db psql -U postgres -d app -f - < 08-unique.sql         # UNIQUE と NULL（最後はエラーになるのが正しい）
```

02〜08 は、01 を流した直後の状態を前提にしています。06 は商品を1件更新します。

## 片付け

```sh
docker compose down -v
```
