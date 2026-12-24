#!/bin/sh
# 使い方: sh 03-crash.sh
# 書いた2秒後に Valkey を強制終了して、残るかを見る
cd "$(dirname "$0")" || exit 1

cli() {
  docker compose exec -T valkey valkey-cli "$@"
}

# 強制終了してから、同じ設定で起動し直す。引数は compose ファイルの指定
kill_and_start() {
  docker compose "$@" kill -s KILL valkey >/dev/null 2>&1
  docker compose "$@" up -d valkey >/dev/null 2>&1
  until cli PING 2>/dev/null | grep -q PONG; do sleep 0.2; done
}

for files in '-f compose.yaml' '-f compose.yaml -f compose.aof.yaml'; do
  echo "--- docker compose $files"
  # shellcheck disable=SC2086
  docker compose $files up -d valkey >/dev/null 2>&1
  until cli PING 2>/dev/null | grep -q PONG; do sleep 0.2; done
  cli FLUSHALL >/dev/null
  cli SAVE >/dev/null
  echo "appendonly: $(cli CONFIG GET appendonly | tail -n 1)"
  echo "SET order:1 paid -> $(cli SET order:1 paid)"
  sleep 2
  # shellcheck disable=SC2086
  kill_and_start $files
  echo "再起動後の GET order:1 -> '$(cli GET order:1)'"
done

# 既定の設定に戻す
docker compose up -d valkey >/dev/null 2>&1
