import { Client, DatabaseError } from 'pg'

// ポートは環境変数 PGPORT で変えられる（指定がなければ 5432）
const client = new Client({
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
})
await client.connect()

let inserted = 0
let errors = 0

// 200人分のメールアドレスを、「なければ登録」する
for (let i = 0; i < 200; i++) {
  const email = `user${i}@example.com`
  const { rows } = await client.query('SELECT id FROM users WHERE email = $1', [
    email,
  ])
  if (rows.length > 0) continue

  try {
    await client.query('INSERT INTO users (email, name) VALUES ($1, $2)', [
      email,
      `user${i}`,
    ])
    inserted++
  } catch (e) {
    // 23505 は unique_violation
    if (!(e instanceof DatabaseError) || e.code !== '23505') throw e
    errors++
  }
}

console.log(`登録 ${inserted} 件、一意制約のエラー ${errors} 件`)
await client.end()
