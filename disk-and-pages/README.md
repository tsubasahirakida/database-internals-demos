# 第2章 ディスクとページ

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql       # 行の場所（ctid）とファイル
docker compose exec -T db psql -U postgres -d app -f - < 02-pageinspect.sql # ページの中身
docker compose exec -T db psql -U postgres -d app -f - < 03-many-rows.sql   # 10万行を足す
docker compose exec -T db psql -U postgres -d app -f - < 04-read-pages.sql  # 何ページ読むか
docker compose exec -T db psql -U postgres -d app -f - < 05-toast.sql       # 大きな値の置き場所
docker compose exec -T db psql -U postgres -d app -f - < 06-select-star.sql # SELECT * が読むページ
docker compose exec -T db psql -U postgres -d app -f - < 07-column-order.sql
```

ファイルの場所は、`01-setup.sql` が表示した番号を使います（番号は環境で変わります）。

```sh
docker compose exec db ls -l /var/lib/postgresql/19/docker/base/16384/<番号>
```

`Planning:` の下の Buffers は、実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
