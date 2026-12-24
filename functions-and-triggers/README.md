# 第19章 関数とトリガー

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql            # 商品と注文10万件
docker compose exec -T db psql -U postgres -d app -f - < 02-sql-function.sql     # SQL 関数の展開
docker compose exec -T db psql -U postgres -d app -f - < 03-immutable-lie.sql    # 嘘の IMMUTABLE
docker compose exec -T db psql -U postgres -d app -f - < 04-generated-column.sql # 生成列
docker compose exec -T db psql -U postgres -d app -f - < 05-updated-at.sql       # updated_at のトリガー
docker compose exec -T db psql -U postgres -d app -f - < 06-history.sql          # 変更履歴のトリガー
sh run-bulk.sh                                                                   # 10万行の UPDATE を3通り、3回
docker compose exec -T db psql -U postgres -d app -f - < 08-procedure.sql        # 小分けに COMMIT
```

`04-generated-column.sql` の3つと `08-procedure.sql` の1つのエラーは、意図したものです。順に実行する前提なので、やり直すときは `docker compose down -v` から始めます。時間は環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
