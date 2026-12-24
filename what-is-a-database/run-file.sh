#!/bin/sh
# 使い方: sh run-file.sh 01-file-store.ts
# counter.json を 0 に戻し、同じスクリプトを2つのプロセスで同時に動かす
cd "$(dirname "$0")" || exit 1
echo '{"n":0}' > counter.json
node "$1" &
node "$1" &
wait
cat counter.json
echo
