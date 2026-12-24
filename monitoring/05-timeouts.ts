import { setTimeout as sleep } from 'node:timers/promises'
import { Client, DatabaseError } from 'pg'

const config = {
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
}

function show(label: string, error: unknown) {
  if (!(error instanceof Error)) throw error
  const code = error instanceof DatabaseError ? error.code : '-'
  console.log(`${label}: ${code} ${error.message}`)
}

// 1. 実行が長すぎる SQL
const first = new Client(config)
await first.connect()
await first.query("SET statement_timeout = '1s'")
try {
  await first.query('SELECT pg_sleep(3)')
} catch (error) {
  show('statement_timeout', error)
}
const { rows } = await first.query<{ ok: number }>('SELECT 1 AS ok')
console.log('同じ接続は使える:', rows[0]!.ok)
await first.end()

// 2. トランザクションを開いたまま、何もしない
const second = new Client(config)
// SQL を送っていない間に切られると、'error' イベントになる。聞いていないとプロセスが落ちる
second.on('error', (error) => show("'error' イベント", error))
await second.connect()
await second.query("SET idle_in_transaction_session_timeout = '1s'")
await second.query('BEGIN')
await second.query("UPDATE orders SET status = 'paid' WHERE id = 1")
await sleep(2000) // 外部の API を待っているつもり
try {
  await second.query('COMMIT')
} catch (error) {
  show('COMMIT', error)
}
