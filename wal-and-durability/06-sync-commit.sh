#!/bin/sh
# synchronous_commit を on と off にして、1行の INSERT をくり返す時間を比べる
cd "$(dirname "$0")" || exit 1

sql() { docker compose exec -T db psql -U postgres -d app -At -c "$1"; }

run() {
  # $1: on または off、$2: 同時接続数、$3: 1接続あたりの回数
  sql "SELECT pg_stat_reset_shared('io')" >/dev/null
  docker compose exec -T -e PGOPTIONS="-c synchronous_commit=$1" db \
    pgbench -U postgres -d app -n -f - -c "$2" -t "$3" < 05-insert.sql |
    grep -E '^(latency average|tps)'
  sleep 1 # 統計が反映されるのを待つ
  # WAL の fsync の回数（PostgreSQL 18 以降の pg_stat_io）
  echo "WAL fsyncs = $(sql "SELECT sum(fsyncs) FROM pg_stat_io WHERE object = 'wal'")"
}

sql 'CHECKPOINT' >/dev/null

for clients in 1 8; do
  for n in 1 2 3; do
    for mode in on off; do
      echo "--- 同時接続 ${clients}、synchronous_commit=${mode}（${n}回目）"
      run "$mode" "$clients" 3000
    done
  done
done
