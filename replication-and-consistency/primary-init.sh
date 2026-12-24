#!/bin/sh
# プライマリの初回起動で1度だけ実行される
set -e

# レプリケーションの接続に使うユーザー（パスワードはデモ用）
psql -v ON_ERROR_STOP=1 -U postgres -d app \
  -c "CREATE ROLE replicator WITH LOGIN REPLICATION PASSWORD 'replicator'"

# レプリケーションの接続は、pg_hba.conf に別の行が要る
echo 'host replication replicator all scram-sha-256' >> "$PGDATA/pg_hba.conf"
