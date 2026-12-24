import { Client } from 'pg'

// 直近の注文100件を、注文者の名前と一緒に取る。3通りの書き方を比べる
const client = new Client({
  connectionString: 'postgres://postgres:postgres@127.0.0.1:5432/app',
})
await client.connect()

type Order = { id: string; user_id: string }
type User = { id: string; name: string }
type Line = { id: string; name: string }

let queries = 0

async function query<T extends object>(sql: string, params: unknown[] = []) {
  queries++
  const { rows } = await client.query<T>(sql, params)
  return rows
}

const latest = 'SELECT id, user_id FROM orders ORDER BY id DESC LIMIT 100'

async function nPlusOne(): Promise<Line[]> {
  const orders = await query<Order>(latest)
  const lines: Line[] = []
  for (const order of orders) {
    const [user] = await query<User>('SELECT id, name FROM users WHERE id = $1', [
      order.user_id,
    ])
    lines.push({ id: order.id, name: user!.name })
  }
  return lines
}

async function join(): Promise<Line[]> {
  return query<Line>(
    `SELECT o.id, u.name
     FROM orders AS o
     JOIN users AS u ON u.id = o.user_id
     ORDER BY o.id DESC
     LIMIT 100`,
  )
}

async function twoQueries(): Promise<Line[]> {
  const orders = await query<Order>(latest)
  const users = await query<User>(
    'SELECT id, name FROM users WHERE id = ANY($1::bigint[])',
    [orders.map((o) => o.user_id)],
  )
  const names = new Map(users.map((u) => [u.id, u.name]))
  return orders.map((o) => ({ id: o.id, name: names.get(o.user_id)! }))
}

const variants = [
  ['N+1', nPlusOne],
  ['JOIN', join],
  ['ANY で2回', twoQueries],
] as const

for (const [label, run] of variants) {
  await run() // 空読み
  const times: number[] = []
  let rows = 0
  queries = 0
  for (let i = 0; i < 30; i++) {
    const start = performance.now()
    rows = (await run()).length
    times.push(performance.now() - start)
  }
  times.sort((a, b) => a - b)
  console.log(
    `${label}: ${rows}行, クエリ ${queries / 30}回, 中央値 ${times[15]!.toFixed(2)}ms`,
  )
}

// 呼ばれた SQL が pg_stat_statements にどう見えるか
await client.query('CREATE EXTENSION IF NOT EXISTS pg_stat_statements')
await client.query('SELECT pg_stat_statements_reset()')
await nPlusOne()
const stats = await client.query(
  `SELECT calls, rows, round(mean_exec_time::numeric, 3) AS mean_ms, query
   FROM pg_stat_statements
   WHERE query LIKE 'SELECT id%'
   ORDER BY calls DESC`,
)
console.table(stats.rows)

await client.end()
