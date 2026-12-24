#!/bin/sh
# 使い方: sh 03-base-backup.sh
# データファイル全体の写し（ベースバックアップ）を取る
cd "$(dirname "$0")" || exit 1

run() {
  docker compose exec -T -u postgres db "$@"
}

docker compose exec -T -u root db chown postgres:postgres /archive /backup

time run pg_basebackup -D /backup/base --checkpoint=fast
run du -sh /backup/base
run ls /backup/base
