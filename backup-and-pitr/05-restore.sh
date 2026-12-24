#!/bin/sh
# 使い方: sh 05-restore.sh
# ベースバックアップを別のコンテナに展開し、WAL を指定した時刻まで再生する
cd "$(dirname "$0")" || exit 1

TARGET="${1:-$(cat target-time.txt)}"
echo "戻したい時刻: $TARGET"

# 前に試した復旧先があれば消す
docker compose --profile restore rm -sf restore >/dev/null 2>&1
docker volume rm backup-and-pitr_restore-data >/dev/null 2>&1

docker compose --profile restore run --rm --no-deps -T -u postgres -e TARGET="$TARGET" restore bash -c '
  set -e
  mkdir -p "$PGDATA"
  chmod 700 "$PGDATA"
  cp -a /backup/base/. "$PGDATA"/
  cat >>"$PGDATA"/postgresql.auto.conf <<CONF
restore_command = '\''cp /archive/%f %p'\''
recovery_target_time = '\''$TARGET'\''
CONF
  touch "$PGDATA"/recovery.signal
'

docker compose --profile restore up -d --wait restore

# 指定した時刻まで再生して止まる（paused）のを待つ
until [ "$(docker compose --profile restore exec -T restore \
  psql -U postgres -d app -At -c 'SELECT pg_get_wal_replay_pause_state()')" = paused ]; do
  # 再生に失敗してサーバーが止まったら、ログを出して終わる
  if [ -z "$(docker compose --profile restore ps --status running -q restore)" ]; then
    docker compose --profile restore logs restore | tail -10
    exit 1
  fi
  sleep 1
done
