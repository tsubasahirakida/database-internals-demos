import { TransactionCanceledException } from '@aws-sdk/client-dynamodb'
import { GetCommand, PutCommand, TransactWriteCommand } from '@aws-sdk/lib-dynamodb'
import { db, TABLE } from './client.ts'

// 注文の作成と在庫の引き当てを、まとめて成功させるか、まとめて失敗させる
const key = { PK: 'PRODUCT#mouse', SK: 'PRODUCT' }
await db.send(new PutCommand({ TableName: TABLE, Item: { ...key, stock: 1 } }))

async function order(orderId: string) {
  try {
    await db.send(
      new TransactWriteCommand({
        TransactItems: [
          {
            Update: {
              TableName: TABLE,
              Key: key,
              UpdateExpression: 'SET stock = stock - :one',
              ConditionExpression: 'stock >= :one',
              ExpressionAttributeValues: { ':one': 1 },
            },
          },
          {
            Put: {
              TableName: TABLE,
              Item: { PK: `ORDER#${orderId}`, SK: 'ITEM#mouse', quantity: 1 },
            },
          },
        ],
      }),
    )
    console.log(`${orderId}: 成功`)
  } catch (error) {
    if (!(error instanceof TransactionCanceledException)) throw error
    const codes = error.CancellationReasons?.map((r) => r.Code).join(', ')
    console.log(`${orderId}: ${error.name}（理由: ${codes}）`)
  }
  const item = await db.send(
    new GetCommand({
      TableName: TABLE,
      Key: { PK: `ORDER#${orderId}`, SK: 'ITEM#mouse' },
      ConsistentRead: true,
    }),
  )
  console.log(`  注文の明細: ${item.Item ? 'ある' : 'ない'}`)
}

await order('900-01')
await order('900-02')
