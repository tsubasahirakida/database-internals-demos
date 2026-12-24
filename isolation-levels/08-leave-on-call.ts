import { Client } from 'pg'
import { inTransaction } from './retry.ts'

const url = 'postgres://postgres:postgres@127.0.0.1:5432/app'

// 2つのトランザクションが、両方とも数え終わるまで待たせる（1回目だけ）
let waiting = 2
let release: () => void
const bothCounted = new Promise<void>((resolve) => (release = resolve))

async function leave(id: number, name: string) {
  const client = new Client({ connectionString: url })
  await client.connect()

  const { result, attempts } = await inTransaction(client, 'SERIALIZABLE', async () => {
    const { rows } = await client.query<{ count: number }>(
      'SELECT count(*)::integer AS count FROM doctors WHERE on_call',
    )
    const count = rows[0]!.count
    if (--waiting === 0) release()
    await bothCounted

    if (count < 2) return `当直が ${count} 人なので外れない`
    await client.query('UPDATE doctors SET on_call = false WHERE id = $1', [id])
    return '当直を外れた'
  })

  console.log(`${name}: ${result}（${attempts} 回目）`)
  await client.end()
}

const admin = new Client({ connectionString: url })
await admin.connect()
await admin.query('UPDATE doctors SET on_call = true')

await Promise.all([leave(1, '佐藤'), leave(2, '鈴木')])

const { rows } = await admin.query<{ count: number }>(
  'SELECT count(*)::integer AS count FROM doctors WHERE on_call',
)
console.log(`当直の人数: ${rows[0]!.count}`)
await admin.end()
