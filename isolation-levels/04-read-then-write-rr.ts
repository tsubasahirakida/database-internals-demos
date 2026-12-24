import { Client } from 'pg'

const client = new Client({
  connectionString: 'postgres://postgres:postgres@127.0.0.1:5432/app',
})
await client.connect()

for (let i = 0; i < 1000; i++) {
  // 第1章の 05b と同じ。分離レベルを Repeatable Read にしただけ
  await client.query('BEGIN ISOLATION LEVEL REPEATABLE READ')
  const { rows } = await client.query<{ n: number }>(
    'SELECT n FROM counters WHERE id = 1',
  )
  const next = rows[0]!.n + 1
  await client.query('UPDATE counters SET n = $1 WHERE id = 1', [next])
  await client.query('COMMIT')
}

await client.end()
