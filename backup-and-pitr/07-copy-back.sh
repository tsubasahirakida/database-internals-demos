#!/bin/sh
# 使い方: sh 07-copy-back.sh
# 復旧先から消えた行だけを取り出し、本番に入れ直す
cd "$(dirname "$0")" || exit 1

db() {
  docker compose exec -T db psql -U postgres -d app -v ON_ERROR_STOP=1 -c "$1"
}
restore() {
  docker compose --profile restore exec -T restore psql -U postgres -d app -c "$1"
}

db 'CREATE TABLE orders_recovered (LIKE orders)'
restore 'COPY orders TO STDOUT' | db 'COPY orders_recovered FROM STDIN'

# 事故の後の行を消さないように、ない id だけを入れる
db 'INSERT INTO orders OVERRIDING SYSTEM VALUE
    SELECT * FROM orders_recovered
    ON CONFLICT (id) DO NOTHING'
db "SELECT status, count(*) FROM orders GROUP BY status ORDER BY count(*) DESC"
db 'DROP TABLE orders_recovered'
