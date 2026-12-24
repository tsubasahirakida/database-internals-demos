import { Client } from 'pg'

// 普段のアプリに見立てた負荷。ポートは PGPORT で変えられる
const client = new Client({
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
})
await client.connect()
await client.query('SELECT pg_stat_statements_reset()')

type Order = { id: string; user_id: string }

let started = performance.now()
function lap(label: string) {
  console.log(`${label}: アプリから見て ${Math.round(performance.now() - started)}ms`)
  started = performance.now()
}

// 1. 第11章の N+1（直近の注文100件と、注文者の名前）を100回
for (let i = 0; i < 100; i++) {
  const { rows } = await client.query<Order>(
    'SELECT id, user_id FROM orders ORDER BY id DESC LIMIT 100',
  )
  for (const order of rows) {
    await client.query('SELECT id, name FROM users WHERE id = $1', [order.user_id])
  }
}
lap('N+1')

// 2. インデックスのない列で探して、並べ替える画面を20回
for (let i = 0; i < 20; i++) {
  await client.query(
    `SELECT id, created_at FROM orders
     WHERE status = $1 ORDER BY created_at DESC LIMIT 20`,
    ['cancelled'],
  )
}
lap('絞り込み')

// 3. 商品ごとの売上の集計を3回
for (let i = 0; i < 3; i++) {
  await client.query(
    `SELECT i.product_id, sum(i.quantity * i.unit_price)
     FROM orders AS o JOIN order_items AS i ON i.order_id = o.id
     WHERE o.status = $1
     GROUP BY i.product_id`,
    ['paid'],
  )
}
lap('集計')

await client.end()
