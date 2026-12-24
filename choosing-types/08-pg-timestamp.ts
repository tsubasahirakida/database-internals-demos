// 同じ瞬間の Date を、timestamp と timestamptz の列に書く。Node のタイムゾーンを変えて2回実行する
import pg from 'pg'

const client = new pg.Client({
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
})
await client.connect()

await client.query(`
  CREATE TABLE IF NOT EXISTS logs (
    process_tz text,
    at_plain timestamp,
    at_tz timestamptz
  )
`)

const instant = new Date('2026-12-25T00:00:00Z')
await client.query('INSERT INTO logs VALUES ($1, $2, $3)', [
  process.env.TZ ?? '(未指定)',
  instant,
  instant,
])

const { rows } = await client.query<{ process_tz: string; at_plain: string; at_tz: string }>(
  'SELECT process_tz, at_plain::text, at_tz::text FROM logs ORDER BY process_tz',
)
console.table(rows)

await client.end()
