#!/bin/sh
# 3通りを3回ずつ実行する。COMPOSE_FILE を指定すれば、別の compose ファイルを使える
set -eu
for i in 1 2 3; do
  for variant in none row statement; do
    docker compose exec -T db psql -U postgres -d app -v variant="$variant" -f - < 07-bulk-update.sql
  done
done
