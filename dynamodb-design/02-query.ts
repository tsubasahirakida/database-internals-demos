import { GetCommand, QueryCommand } from '@aws-sdk/lib-dynamodb'
import { db, TABLE } from './client.ts'

type Item = Record<string, unknown>

const show = (items: Item[]) => {
  for (const item of items) {
    const { PK, SK, ...rest } = item
    console.log(`  ${PK} | ${SK} | ${JSON.stringify(rest)}`)
  }
}

console.log('--- 1. 利用者の情報を取る（GetItem）')
const profile = await db.send(
  new GetCommand({ TableName: TABLE, Key: { PK: 'USER#042', SK: 'PROFILE' } }),
)
show([profile.Item!])

console.log('--- 2. 利用者と新しい注文2件を、1回で取る（Query）')
const recent = await db.send(
  new QueryCommand({
    TableName: TABLE,
    KeyConditionExpression: 'PK = :pk',
    ExpressionAttributeValues: { ':pk': 'USER#042' },
    ScanIndexForward: false, // ソートキーの大きい順
    Limit: 3,
  }),
)
show(recent.Items!)

console.log('--- 3. 利用者の、4月から6月の注文（ソートキーの範囲）')
const spring = await db.send(
  new QueryCommand({
    TableName: TABLE,
    KeyConditionExpression: 'PK = :pk AND SK BETWEEN :from AND :to',
    ExpressionAttributeValues: {
      ':pk': 'USER#042',
      ':from': 'ORDER#2026-04-01',
      ':to': 'ORDER#2026-07-01',
    },
  }),
)
show(spring.Items!)

console.log('--- 4. 注文の明細（Query）')
const lines = await db.send(
  new QueryCommand({
    TableName: TABLE,
    KeyConditionExpression: 'PK = :pk AND begins_with(SK, :prefix)',
    ExpressionAttributeValues: { ':pk': 'ORDER#042-10', ':prefix': 'ITEM#' },
  }),
)
show(lines.Items!)
