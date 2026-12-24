#!/bin/sh
# 範囲の列のインデックスを変えて、1万行の INSERT を3回ずつ測る
set -eu
for round in 1 2 3; do
  for kind in none btree hash brin gist; do
    echo "=== ${kind}（${round}回目）"
    docker compose exec -T db psql -U postgres -d app -v kind="$kind" -f - < 08-write-cost-range.sql
  done
done
