#!/bin/sh
# 使い方: sh 02-pg-dump.sh
# 論理バックアップを取り、消してしまった1テーブルだけを戻す
cd "$(dirname "$0")" || exit 1

psql() {
  docker compose exec -T db psql -U postgres -d app -c "$1"
}
run() {
  docker compose exec -T -u postgres db "$@"
}

docker compose exec -T -u root db chown postgres:postgres /archive /backup

echo '--- pg_dump'
time run pg_dump -Fc -f /backup/app.dump app
run ls -lh /backup/app.dump

echo '--- ダンプの後の変更'
psql "INSERT INTO coupons VALUES ('AUTUMN', 100)"

echo '--- 事故'
psql 'DELETE FROM coupons'

echo '--- coupons だけを戻す'
run pg_restore --data-only --table=coupons -d app /backup/app.dump
psql 'SELECT * FROM coupons ORDER BY discount DESC'
