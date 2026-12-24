# 第18章 組み込み関数

PostgreSQL 19.0、Node.js 26.15.1、pg 8.23.1 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
npm install
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql             # 小さなショップ
docker compose exec -T db psql -U postgres -d app -f - < 02-null-and-strings.sql  # NULL と文字列
docker compose exec -T db psql -U postgres -d app -f - < 03-now.sql               # now() と clock_timestamp()
docker compose exec -T db psql -U postgres -d app -f - < 04-timezone.sql          # 日付の区切りとタイムゾーン
docker compose exec -T db psql -U postgres -d app -f - < 05-volatility.sql        # 関数の揮発性とインデックス
docker compose exec -T db psql -U postgres -d app -f - < 06-aggregate-and-json.sql # FILTER、jsonb_agg
node 07-json-types.ts                                                              # JSON の中の型
```

`02-null-and-strings.sql` の最後の手前の `division by zero` と、`05-volatility.sql` の最後の `functions in index expression must be marked IMMUTABLE` は、意図したエラーです。`05-volatility.sql` は、実行した時刻から過去へ向けてログを作るので、件数は実行のたびに1件ほど変わることがあります。

## 片付け

```sh
docker compose down -v
```
