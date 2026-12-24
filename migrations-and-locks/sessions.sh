# 3つの psql（セッション A、B、C）を開いたままにして、決まった順で SQL を送る
# 使い方: . ./sessions.sh の後で open_session A / run A 'SQL;' / close_sessions

WORK="$(mktemp -d)"
STEP=0

open_session() {
  mkfifo "$WORK/$1.in"
  # -X は設定ファイルを読まない指定。2>&1 はコンテナの中で、エラーを出力の順に混ぜる
  docker compose exec -T db sh -c 'psql -U postgres -d app -X 2>&1' \
    <"$WORK/$1.in" >"$WORK/$1.out" &
  eval "PID_$1=$!"
  case "$1" in
    A) exec 3>"$WORK/A.in" ;;
    B) exec 4>"$WORK/B.in" ;;
    C) exec 5>"$WORK/C.in" ;;
  esac
  # エラーに SQLSTATE を出す
  send "$1" '\set VERBOSITY verbose'
  # pg_stat_activity で見分けるための名前
  send "$1" "SET application_name = '$1';"
  run "$1" 'SELECT 1;' >/dev/null
}

send() {
  case "$1" in
    A) printf '%s\n' "$2" >&3 ;;
    B) printf '%s\n' "$2" >&4 ;;
    C) printf '%s\n' "$2" >&5 ;;
  esac
}

# 印の行が出力に現れるまで待つ
wait_mark() {
  i=0
  while ! grep -q "^__mark_$2\$" "$WORK/$1.out"; do
    sleep 0.1
    i=$((i + 1))
    if [ "$i" -gt 600 ]; then
      echo "タイムアウト: セッション $1" >&2
      exit 1
    fi
  done
}

# 前回表示した所から後の出力を表示する
show_new() {
  seen="$(cat "$WORK/$1.seen" 2>/dev/null || echo 0)"
  total="$(wc -l <"$WORK/$1.out")"
  tail -n +"$((seen + 1))" "$WORK/$1.out" | grep -v '^__mark_'
  echo "$total" >"$WORK/$1.seen"
}

# SQL を送り、結果が返るまで待つ
run() {
  STEP=$((STEP + 1))
  printf '\n[セッション %s] %s\n' "$1" "$2"
  send "$1" "$2"
  send "$1" "\\echo __mark_$STEP"
  wait_mark "$1" "$STEP"
  show_new "$1"
}

# SQL を送り、返らないこと（待たされていること）を確かめる
run_blocked() {
  STEP=$((STEP + 1))
  eval "BLOCKED_$1=$STEP"
  printf '\n[セッション %s] %s\n' "$1" "$2"
  send "$1" "$2"
  send "$1" "\\echo __mark_$STEP"
  sleep 1
  if grep -q "^__mark_$STEP\$" "$WORK/$1.out"; then
    show_new "$1"
    eval "BLOCKED_$1="
  else
    echo "（1秒たっても返らない。待っている）"
  fi
}

# run_blocked で送った SQL の結果を受け取る
resume() {
  eval "step=\$BLOCKED_$1"
  # すでに結果を表示していれば何もしない
  [ -n "$step" ] || return 0
  wait_mark "$1" "$step"
  printf '\n[セッション %s] 待っていた SQL の結果\n' "$1"
  show_new "$1"
}

close_sessions() {
  exec 3>&- 4>&- 5>&-
  wait
  rm -rf "$WORK"
}
