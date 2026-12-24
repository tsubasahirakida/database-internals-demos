# 第21章 主キー

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-load.sql    # 100万行を3通りで入れる（数十秒）
docker compose exec -T db psql -U postgres -d app -f - < 02-size.sql    # 大きさと葉の詰まり具合
docker compose exec -T db psql -U postgres -d app -f - < 03-append.sql  # 1万行を足したときの WAL
docker compose exec -T db psql -U postgres -d app -f - < 04-values.sql  # UUID の中身、text との比較、IDENTITY
```

時間は環境や実行のたびに変わります。大きさや WAL の量も少し変わります。
`04-values.sql` は、エラーになる文をわざと含みます。
`01-load.sql` はテーブルを作り直すので、何度でも実行できます。

## 片付け

```sh
docker compose down -v
```
