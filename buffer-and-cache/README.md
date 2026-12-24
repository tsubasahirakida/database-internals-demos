# 第3章 メモリに載せる

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql       # 商品10万行と注文100万行
docker compose restart db                                                    # 共有バッファを空にする
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 02-read-twice.sql  # 同じ集計を2回
docker compose exec -T db psql -U postgres -d app -f - < 03-buffercache.sql # 載っているページ数
docker compose exec -T db psql -U postgres -d app -f - < 05-stat-io.sql     # 累計の読み出し
docker compose exec -T db psql -U postgres -d app -f - < 04-dirty.sql       # 書き換えたページ
sh 06-not-yet-on-disk.sh                                                     # ファイルに届くのはいつか
```

時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
