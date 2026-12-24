import {
  DescribeTableCommand,
  UpdateTableCommand,
} from '@aws-sdk/client-dynamodb'
import { QueryCommand, ScanCommand, UpdateCommand } from '@aws-sdk/lib-dynamodb'
import { db, errorLine, raw, TABLE } from './client.ts'

// 後から増えたパターン：「支払い待ち（pending）の注文を、古い順に」
const byStatus = new QueryCommand({
  TableName: TABLE,
  IndexName: 'pending-orders',
  KeyConditionExpression: 'GSI1PK = :pk',
  ExpressionAttributeValues: { ':pk': 'PENDING' },
  Limit: 3,
})

console.log('--- GSI を足す前')
try {
  await db.send(byStatus)
} catch (error) {
  console.log(errorLine(error))
}

await raw.send(
  new UpdateTableCommand({
    TableName: TABLE,
    AttributeDefinitions: [
      { AttributeName: 'GSI1PK', AttributeType: 'S' },
      { AttributeName: 'GSI1SK', AttributeType: 'S' },
    ],
    GlobalSecondaryIndexUpdates: [
      {
        Create: {
          IndexName: 'pending-orders',
          KeySchema: [
            { AttributeName: 'GSI1PK', KeyType: 'HASH' },
            { AttributeName: 'GSI1SK', KeyType: 'RANGE' },
          ],
          Projection: { ProjectionType: 'ALL' },
        },
      },
    ],
  }),
)
// インデックスが使える状態になるまで待つ
for (;;) {
  const { Table } = await raw.send(new DescribeTableCommand({ TableName: TABLE }))
  if (Table?.GlobalSecondaryIndexes?.[0]?.IndexStatus === 'ACTIVE') break
  await new Promise((resolve) => setTimeout(resolve, 200))
}

console.log('--- GSI を足した直後（既存の項目には GSI1PK がない）')
console.log(`Count=${(await db.send(byStatus)).Count}`)

// 既存の pending の注文に、インデックスのキーになる属性を書き足す（バックフィル）
const pending = await db.send(
  new ScanCommand({
    TableName: TABLE,
    FilterExpression: '#s = :status',
    ExpressionAttributeNames: { '#s': 'status' },
    ExpressionAttributeValues: { ':status': 'pending' },
  }),
)
for (const item of pending.Items!) {
  await db.send(
    new UpdateCommand({
      TableName: TABLE,
      Key: { PK: item.PK, SK: item.SK },
      UpdateExpression: 'SET GSI1PK = :pk, GSI1SK = :sk',
      ExpressionAttributeValues: { ':pk': 'PENDING', ':sk': item.SK },
    }),
  )
}
console.log(`--- ${pending.Count} 件に書き足した後`)
const found = await db.send(byStatus)
for (const item of found.Items!) console.log(`  ${item.PK} | ${item.GSI1SK}`)

console.log('--- GSI で強い整合性の読み取りを指定する')
try {
  await db.send(
    new QueryCommand({ ...byStatus.input, ConsistentRead: true }),
  )
} catch (error) {
  console.log(errorLine(error))
}

// 支払われたら GSI1PK を消す。インデックスからも消える
const first = found.Items![0]!
await db.send(
  new UpdateCommand({
    TableName: TABLE,
    Key: { PK: first.PK, SK: first.SK },
    UpdateExpression: 'SET #s = :paid REMOVE GSI1PK, GSI1SK',
    ExpressionAttributeNames: { '#s': 'status' },
    ExpressionAttributeValues: { ':paid': 'paid' },
  }),
)
const after = await db.send(new QueryCommand({ ...byStatus.input, Limit: undefined }))
console.log(`--- 1件を paid にした後の pending の件数: ${after.Count}`)
