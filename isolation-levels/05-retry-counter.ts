import { Client } from 'pg'
import { inTransaction } from './retry.ts'

const client = new Client({
  connectionString: 'postgres://postgres:postgres@127.0.0.1:5432/app',
})
await client.connect()

let attempts = 0
for (let i = 0; i < 1000; i++) {
  const done = await inTransaction(
    client,
    'REPEATABLE READ',
    async () => {
      const { rows } = await client.query<{ n: number }>(
        'SELECT n FROM counters WHERE id = 1',
      )
      await client.query('UPDATE counters SET n = $1 WHERE id = 1', [
        rows[0]!.n + 1,
      ])
    },
    100,
  )
  attempts += done.attempts
}

console.log(`1000回の加算に ${attempts} 回のトランザクションを使った`)
await client.end()
