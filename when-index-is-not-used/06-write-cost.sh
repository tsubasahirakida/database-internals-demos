#!/bin/sh
# インデックス0本、1本、5本で INSERT を3回ずつ測る
set -eu
for round in 1 2 3; do
  for n in 0 1 5; do
    n1=false
    n5=false
    [ "$n" = 1 ] && n1=true
    [ "$n" = 5 ] && n5=true
    echo "=== インデックス ${n} 本（${round}回目）"
    docker compose exec -T db psql -U postgres -d app -v n1="$n1" -v n5="$n5" -f - < 06-write-cost.sql
  done
done
