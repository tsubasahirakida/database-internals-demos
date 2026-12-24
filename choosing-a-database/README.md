# 第27章 DB の選び分け

PostgreSQL 19.0 と pgvector 1.0.0（`pgvector/pgvector:1.0.0-pg19`）で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql          # 乱数のベクトル1万件
docker compose exec -T db psql -U postgres -d app -f - < 02-exact-vs-hnsw.sql  # 厳密な検索と HNSW
docker compose exec -T db psql -U postgres -d app -f - < 03-recall.sql         # 上位10件の一致数
docker compose exec -T db psql -U postgres -d app -f - < 04-filter.sql         # 条件との組み合わせ
docker compose exec -T db psql -U postgres -d app -f - < 05-textsearch.sql     # 全文検索と日本語
sh 06-cache-tables.sh                                                           # UNLOGGED とマテリアライズドビュー
```

ベクトルは乱数で作っていて、意味のある埋め込みではありません。HNSW のインデックスは作るたびに形が変わるため、`03-recall.sql` の数は少し変わります。

`06-cache-tables.sh` は、このフォルダのコンテナ（`db`）だけを強制終了して、起動し直します。

## 片付け

```sh
docker compose down -v
```
