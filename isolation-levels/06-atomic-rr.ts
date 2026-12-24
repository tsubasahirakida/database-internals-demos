import { Client, DatabaseError } from 'pg'

const client = new Client({
  connectionString: 'postgres://postgres:postgres@127.0.0.1:5432/app',
  // このセッションの既定の分離レベルを Repeatable Read にする
  options: '-c default_transaction_isolation=repeatable\\ read',
})
await client.connect()

let failed = 0
for (let i = 0; i < 1000; i++) {
  try {
    // 第1章の 04 と同じ、1文で足す形。BEGIN は書かない
    await client.query('UPDATE counters SET n = n + 1 WHERE id = 1')
  } catch (error) {
    if (!(error instanceof DatabaseError) || error.code !== '40001') throw error
    failed += 1
  }
}

console.log(`失敗した UPDATE: ${failed} 回`)
await client.end()
