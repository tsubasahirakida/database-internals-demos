import { Client } from 'pg'

const client = new Client({
  connectionString: 'postgres://postgres:postgres@127.0.0.1:5432/app',
})
await client.connect()

for (let i = 0; i < 1000; i++) {
  await client.query('UPDATE counters SET n = n + 1 WHERE id = 1')
}

await client.end()
