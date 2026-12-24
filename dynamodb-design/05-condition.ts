import {
  DeleteCommand,
  GetCommand,
  PutCommand,
  UpdateCommand,
} from '@aws-sdk/lib-dynamodb'
import { db, TABLE } from './client.ts'

const key = { PK: 'PRODUCT#keyboard', SK: 'PRODUCT' }

const reset = (stock: number) =>
  db.send(new PutCommand({ TableName: TABLE, Item: { ...key, stock } }))

const stock = async () =>
  (await db.send(new GetCommand({ TableName: TABLE, Key: key, ConsistentRead: true })))
    .Item!.stock as number

// 読んで、確かめて、書く
async function buyByReadWrite() {
  const current = await stock()
  if (current < 1) return false
  await db.send(
    new UpdateCommand({
      TableName: TABLE,
      Key: key,
      UpdateExpression: 'SET stock = :next',
      ExpressionAttributeValues: { ':next': current - 1 },
    }),
  )
  return true
}

// 条件と更新を1回の書き込みにまとめる
async function buyByCondition() {
  try {
    await db.send(
      new UpdateCommand({
        TableName: TABLE,
        Key: key,
        UpdateExpression: 'SET stock = stock - :one',
        ConditionExpression: 'stock >= :one',
        ExpressionAttributeValues: { ':one': 1 },
      }),
    )
    return true
  } catch (error) {
    if ((error as Error).name === 'ConditionalCheckFailedException') return false
    throw error
  }
}

for (const [label, buy] of [
  ['読んでから書く', buyByReadWrite],
  ['条件付き書き込み', buyByCondition],
] as const) {
  await reset(10)
  const results = await Promise.all(Array.from({ length: 30 }, () => buy()))
  const sold = results.filter(Boolean).length
  console.log(`${label}: 在庫10に30人 -> 買えた ${sold} 人、残り ${await stock()}`)
}

// なければ入れる（同じメールアドレスの登録を、2つ同時に流す）
await db.send(
  new DeleteCommand({
    TableName: TABLE,
    Key: { PK: 'EMAIL#sato@example.com', SK: 'EMAIL' },
  }),
)
const register = (userId: string) =>
  db
    .send(
      new PutCommand({
        TableName: TABLE,
        Item: { PK: 'EMAIL#sato@example.com', SK: 'EMAIL', userId },
        ConditionExpression: 'attribute_not_exists(PK)',
      }),
    )
    .then(() => `${userId}: 登録した`)
    .catch((error: Error) => `${userId}: ${error.name}: ${error.message}`)

for (const line of await Promise.all([register('201'), register('202')])) {
  console.log(line)
}
