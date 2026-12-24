# mysql-and-sqlite

第23章「MySQL（InnoDB）と SQLite」のデモです。MySQL 9.7.4、PostgreSQL 19.0、Node.js 26.15.1 で確認しています。

```sh
docker compose up -d --wait
npm install

# MySQL の SQL を流す
docker compose exec -T -e MYSQL_PWD=mysql mysql mysql -uroot --table app < 01-clustered.sql

# 2つのセッション（MySQL と PostgreSQL）
node 02-read-then-write.ts
node 03-counter.ts
node 03-counter.ts for-update
node 04-gap-lock.ts

# DDL の ROLLBACK
docker compose exec -T -e MYSQL_PWD=mysql mysql mysql -uroot --table app < 05-ddl-mysql.sql
docker compose exec -T db psql -U postgres -d app -f - < 05-ddl-postgres.sql

# 大文字と小文字（MySQL 側は最後の INSERT がエラーになります）
docker compose exec -T -e MYSQL_PWD=mysql mysql mysql -uroot --table app < 06-compare-mysql.sql
docker compose exec -T db psql -U postgres -d app -f - < 06-compare-postgres.sql

# SQLite（Docker は要りません）
node 07-sqlite-writers.ts
node 08-sqlite-read-then-write.ts
node 09-sqlite-strict.ts

docker compose down -v
```

接続先のポートは、環境変数 `MYSQL_PORT`、`PGPORT` で変えられます。
