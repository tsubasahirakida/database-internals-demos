#!/bin/sh
# インデックスの種類を変えて、1万行の INSERT を3回ずつ測る
set -eu
docker compose exec -T db psql -U postgres -d app -c 'CREATE EXTENSION IF NOT EXISTS pg_trgm'
for round in 1 2 3; do
  for kind in none btree gin_path gin gin_nofast trgm; do
    echo "=== ${kind}（${round}回目）"
    docker compose exec -T db psql -U postgres -d app -v kind="$kind" -f - < 07-write-cost.sql
  done
done
