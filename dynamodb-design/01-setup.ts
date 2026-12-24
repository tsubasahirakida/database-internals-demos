import {
  CreateTableCommand,
  DeleteTableCommand,
  ResourceNotFoundException,
  waitUntilTableExists,
} from '@aws-sdk/client-dynamodb'
import { BatchWriteCommand } from '@aws-sdk/lib-dynamodb'
import { db, raw, TABLE } from './client.ts'

// テーブルを作り直す。キーは PK（パーティションキー）と SK（ソートキー）の2つ
try {
  await raw.send(new DeleteTableCommand({ TableName: TABLE }))
} catch (error) {
  if (!(error instanceof ResourceNotFoundException)) throw error
}

await raw.send(
  new CreateTableCommand({
    TableName: TABLE,
    AttributeDefinitions: [
      { AttributeName: 'PK', AttributeType: 'S' },
      { AttributeName: 'SK', AttributeType: 'S' },
    ],
    KeySchema: [
      { AttributeName: 'PK', KeyType: 'HASH' },
      { AttributeName: 'SK', KeyType: 'RANGE' },
    ],
    BillingMode: 'PAY_PER_REQUEST',
  }),
)
await waitUntilTableExists({ client: raw, maxWaitTime: 30 }, { TableName: TABLE })

// 利用者 100人、1人あたり注文 10件、商品 3つ
const items: Record<string, unknown>[] = []
const statuses = ['shipped', 'shipped', 'shipped', 'paid', 'paid', 'paid', 'paid', 'paid', 'paid', 'pending']
for (let u = 1; u <= 100; u++) {
  const userId = String(u).padStart(3, '0')
  items.push({ PK: `USER#${userId}`, SK: 'PROFILE', name: `user${u}` })
  for (let o = 1; o <= 10; o++) {
    const createdAt = `2026-${String(o).padStart(2, '0')}-01T10:00:00Z`
    const orderId = `${userId}-${String(o).padStart(2, '0')}`
    items.push({
      PK: `USER#${userId}`,
      SK: `ORDER#${createdAt}#${orderId}`,
      orderId,
      status: statuses[(u + o) % 10],
      total: ((u * 7 + o * 13) % 20) * 1000 + 1000,
    })
    items.push({ PK: `ORDER#${orderId}`, SK: 'ITEM#keyboard', quantity: 1, unitPrice: 9800 })
    items.push({ PK: `ORDER#${orderId}`, SK: 'ITEM#mouse', quantity: 2, unitPrice: 3200 })
  }
}
for (const [id, stock] of [['keyboard', 10], ['mouse', 10], ['monitor', 10]] as const) {
  items.push({ PK: `PRODUCT#${id}`, SK: 'PRODUCT', stock })
}

// BatchWriteItem は1回 25件まで。書けなかった分は送り直す
for (let i = 0; i < items.length; i += 25) {
  let request: Record<string, unknown[]> | undefined = {
    [TABLE]: items.slice(i, i + 25).map((Item) => ({ PutRequest: { Item } })),
  }
  while (request && Object.keys(request).length > 0) {
    const result: { UnprocessedItems?: Record<string, unknown[]> } = await db.send(
      new BatchWriteCommand({ RequestItems: request as never }),
    )
    request = result.UnprocessedItems
  }
}
console.log(`${items.length} 件を書き込んだ`)
