import { setTimeout as sleep } from 'node:timers/promises'
import { Client, DatabaseError } from 'pg'

const config = {
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
}
const a = new Client(config)
const b = new Client(config)
await a.connect()
await b.connect()

// A が未確定のまま持っている行に、B が sql をぶつける
async function race(label: string, sql: string) {
  await a.query('TRUNCATE users RESTART IDENTITY')
  await a.query('BEGIN')
  await a.query(
    "INSERT INTO users (email, name) VALUES ('sato@example.com', 'A が登録')",
  )

  // 失敗しても拾えるように、結果は値にして受け取る
  const pending = b.query(sql).then(
    (r) => ({ rows: r.rows as unknown[] }),
    (e: unknown) => ({ error: e }),
  )
  await sleep(500) // B は A の COMMIT を待っている
  await a.query('COMMIT')

  const result = await pending
  console.log(`--- ${label}`)
  if ('rows' in result) {
    console.log('B が受け取った行:', result.rows)
  } else if (result.error instanceof DatabaseError) {
    console.log(`B のエラー: ${result.error.code} ${result.error.message}`)
    if (result.error.detail) console.log(result.error.detail)
  } else {
    throw result.error
  }
}

await race(
  'DO NOTHING と SELECT を1文にまとめる',
  `WITH ins AS (
     INSERT INTO users (email, name) VALUES ('sato@example.com', 'B が登録')
     ON CONFLICT (email) DO NOTHING
     RETURNING id, name
   )
   SELECT id, name FROM ins
   UNION ALL
   SELECT id, name FROM users WHERE email = 'sato@example.com'`,
)

await race(
  'ON CONFLICT DO SELECT',
  `INSERT INTO users (email, name) VALUES ('sato@example.com', 'B が登録')
   ON CONFLICT (email) DO SELECT
   RETURNING id, name`,
)

await race(
  'ON CONFLICT DO UPDATE',
  `INSERT INTO users (email, name) VALUES ('sato@example.com', 'B が登録')
   ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name
   RETURNING id, name`,
)

await race(
  'MERGE',
  `MERGE INTO users AS u
   USING (VALUES ('sato@example.com', 'B が登録')) AS s (email, name)
   ON u.email = s.email
   WHEN MATCHED THEN UPDATE SET name = s.name
   WHEN NOT MATCHED THEN INSERT (email, name) VALUES (s.email, s.name)
   RETURNING u.id, u.name`,
)

await b.query("SET default_transaction_isolation = 'repeatable read'")
await race(
  'ON CONFLICT DO UPDATE（B は Repeatable Read）',
  `INSERT INTO users (email, name) VALUES ('sato@example.com', 'B が登録')
   ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name
   RETURNING id, name`,
)

await a.end()
await b.end()
