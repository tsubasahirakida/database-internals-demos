# 第6章 複合インデックス

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql          # 注文100万行
docker compose exec -T db psql -U postgres -d app -f - < 02-column-order.sql   # 列の順
docker compose exec -T db psql -U postgres -d app -f - < 03-order-by.sql       # ORDER BY と LIMIT
docker compose exec -T db psql -U postgres -d app -f - < 04-leading-column.sql # 先頭の列がないとき
docker compose exec -T db psql -U postgres -d app -f - < 05-two-indexes.sql    # 1列ずつ2つ
```

`orders` は第5章と同じ 100万行ですが、`created_at` だけ 2025年の1年に30秒おきで散らしています。

02〜05 は、使ったインデックスを最後に消します。時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
