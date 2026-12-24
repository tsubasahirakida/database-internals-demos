import { Client, DatabaseError } from 'pg'

// 上限まで接続を開く。自分の手元のコンテナだけで実行する
const opened: Client[] = []

async function openUntilError(user: string, password: string) {
  let count = 0
  for (;;) {
    const client = new Client({ host: '127.0.0.1', user, password, database: 'app' })
    try {
      await client.connect()
    } catch (error) {
      if (!(error instanceof DatabaseError)) throw error
      console.log(`${user}: ${count}本まで開けた。次は ${error.code} ${error.message}`)
      return
    }
    opened.push(client)
    count++
  }
}

await openUntilError('app_web', 'app_web')
// 予約してある分は、スーパーユーザーだけが使える
await openUntilError('postgres', 'postgres')

const { rows } = await opened.at(-1)!.query<{ usename: string; state: string; count: string }>(
  `SELECT usename, state, count(*) FROM pg_stat_activity
   WHERE backend_type = 'client backend' GROUP BY 1, 2 ORDER BY 1, 2`,
)
console.table(rows)

await Promise.all(opened.map((client) => client.end()))
