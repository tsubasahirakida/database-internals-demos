import { Redis } from 'iovalkey'

// 2つの接続が、それぞれ 1,000回カウンタを増やす
const port = Number(process.env.VALKEY_PORT ?? 6379)
const a = new Redis({ port })
const b = new Redis({ port })

async function getThenSet(client: Redis) {
  for (let i = 0; i < 1000; i++) {
    const current = Number(await client.get('counter'))
    await client.set('counter', current + 1)
  }
}

async function incr(client: Redis) {
  for (let i = 0; i < 1000; i++) await client.incr('counter')
}

for (const [label, work] of [
  ['GET して SET', getThenSet],
  ['INCR', incr],
] as const) {
  await a.set('counter', 0)
  await Promise.all([work(a), work(b)])
  console.log(`${label}: ${await a.get('counter')}`)
}

a.disconnect()
b.disconnect()
