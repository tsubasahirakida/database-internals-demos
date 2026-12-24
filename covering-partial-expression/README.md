# 第7章 Index Only Scan、部分インデックス、式インデックス

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql          # 注文100万行と利用者1万人
docker compose exec -T db psql -U postgres -d app -f - < 02-index-only.sql     # Index Only Scan と Heap Fetches
docker compose exec -T db psql -U postgres -d app -f - < 03-vacuum.sql         # VACUUM で戻る条件
docker compose exec -T db psql -U postgres -d app -f - < 04-include.sql        # INCLUDE
docker compose exec -T db psql -U postgres -d app -f - < 05-partial.sql        # 部分インデックス
docker compose exec -T db psql -U postgres -d app -f - < 06-partial-unique.sql # 部分 UNIQUE
docker compose exec -T db psql -U postgres -d app -f - < 07-expression.sql     # 式インデックス
```

`02` から順に実行します（`02` が作ったインデックスを `03`、`04` が使います）。`06` と `07` にはエラーになる文が含まれます（意図した動きです）。やり直すときは `01-setup.sql` から実行します。`02` は `orders` の autovacuum を止めます（デモ専用の設定です）。

## 片付け

```sh
docker compose down -v
```
