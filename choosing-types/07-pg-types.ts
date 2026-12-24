// pg が、型ごとに何を返すかを確かめる
import pg from 'pg'

const client = new pg.Client({
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
})
await client.connect()

const { rows } = await client.query(`
  SELECT 1::integer AS int4,
         9007199254740993::bigint AS int8,
         0.1::numeric + 0.2::numeric AS num,
         true AS bool,
         '2026-12-25 09:00:00.123456+09'::timestamptz AS tstz,
         '2026-12-25'::date AS day,
         '{"n": 9007199254740993}'::jsonb AS doc
`)

const row: Record<string, unknown> = rows[0] ?? {}
for (const [name, value] of Object.entries(row)) {
  const shown = value instanceof Date ? value.toISOString() : JSON.stringify(value)
  const kind = value instanceof Date ? 'Date' : typeof value
  console.log(name.padEnd(5), kind.padEnd(7), shown)
}

// 文字列のまま足すと、連結になる
const { rows: sum } = await client.query<{ total: string }>(
  'SELECT sum(g) AS total FROM generate_series(1, 4) AS g',
)
const total = sum[0]?.total ?? '0'
console.log('total + 1 =', total + 1)
console.log('Number(total) + 1 =', Number(total) + 1)
console.log('Number.MAX_SAFE_INTEGER =', Number.MAX_SAFE_INTEGER)

await client.end()
