import { Client } from 'pg'

const client = new Client({
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
})
await client.connect()

let inserted = 0
let skipped = 0

for (let i = 0; i < 200; i++) {
  const { rowCount } = await client.query(
    `INSERT INTO users (email, name) VALUES ($1, $2)
     ON CONFLICT (email) DO NOTHING`,
    [`user${i}@example.com`, `user${i}`],
  )
  if (rowCount === 1) inserted++
  else skipped++
}

console.log(`登録 ${inserted} 件、すでにあった ${skipped} 件`)
await client.end()
