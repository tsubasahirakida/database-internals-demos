import { createConnection } from 'mysql2/promise'
import type { RowDataPacket } from 'mysql2/promise'

// 2つの接続が、それぞれ 1,000回「読む、足す、書く」をする（MySQL、既定の Repeatable Read）
const lock = process.argv[2] === 'for-update' ? ' FOR UPDATE' : ''
const options = {
  host: '127.0.0.1',
  port: Number(process.env.MYSQL_PORT ?? 3306),
  user: 'root',
  password: 'mysql',
  database: 'app',
}

const setup = await createConnection(options)
await setup.query('DROP TABLE IF EXISTS counters')
await setup.query('CREATE TABLE counters (id INTEGER PRIMARY KEY, n INTEGER NOT NULL)')
await setup.query('INSERT INTO counters VALUES (1, 0)')

let errors = 0
async function worker() {
  const c = await createConnection(options)
  for (let i = 0; i < 1000; i++) {
    try {
      await c.query('START TRANSACTION')
      const [rows] = await c.query<RowDataPacket[]>(
        `SELECT n FROM counters WHERE id = 1${lock}`,
      )
      const next = (rows[0]!.n as number) + 1
      await c.query('UPDATE counters SET n = ? WHERE id = 1', [next])
      await c.query('COMMIT')
    } catch {
      errors++
      await c.query('ROLLBACK')
    }
  }
  await c.end()
}

await Promise.all([worker(), worker()])
const [rows] = await setup.query<RowDataPacket[]>('SELECT n FROM counters WHERE id = 1')
console.log(`n = ${rows[0]!.n}（エラー ${errors} 回）`)
await setup.end()
