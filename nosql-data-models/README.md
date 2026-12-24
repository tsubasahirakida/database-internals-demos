# nosql-data-models

第24章「NoSQL のデータモデル」のデモです。Valkey 9.2.2、MongoDB 9.0.9、PostgreSQL 19.0、Node.js 26.15.1 で確認しています。

```sh
docker compose up -d --wait
npm install

# Valkey
docker compose exec -T valkey valkey-cli < 01-valkey.txt
node 02-counter.ts
sh 03-crash.sh

# MongoDB
docker compose exec -T mongo mongosh --quiet app /demo/04-document.js
docker compose exec -T mongo mongosh --quiet app /demo/05-explain.js

# PostgreSQL（最後の INSERT は外部キー違反になります）
docker compose exec -T db psql -U postgres -d app -f - < 06-postgres.sql

docker compose down -v
```

`02-counter.ts` の接続先のポートは、環境変数 `VALKEY_PORT` で変えられます。
