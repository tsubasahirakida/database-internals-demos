import { Client } from 'pg'

const client = new Client({
  connectionString: 'postgres://postgres:postgres@127.0.0.1:5432/app',
})
await client.connect()

let conflicts = 0
for (let i = 0; i < 1000; i++) {
  for (;;) {
    const { rows } = await client.query<{ n: number; version: number }>(
      'SELECT n, version FROM counters WHERE id = 1',
    )
    const { n, version } = rows[0]!
    // 読んだ後に誰かが更新していれば version が変わっているので、0行の更新になる
    const result = await client.query(
      'UPDATE counters SET n = $1, version = version + 1 WHERE id = 1 AND version = $2',
      [n + 1, version],
    )
    if (result.rowCount === 1) break
    conflicts++
  }
}

console.log(`1000回の加算で、衝突を ${conflicts} 回やり直した`)
await client.end()
