import { QueryCommand, ScanCommand } from '@aws-sdk/lib-dynamodb'
import { db, errorLine, TABLE } from './client.ts'

console.log('--- キーで引く：Query')
const query = await db.send(
  new QueryCommand({
    TableName: TABLE,
    KeyConditionExpression: 'PK = :pk AND begins_with(SK, :prefix)',
    ExpressionAttributeValues: { ':pk': 'USER#042', ':prefix': 'ORDER#' },
    ReturnConsumedCapacity: 'TOTAL',
  }),
)
console.log(`Count=${query.Count} ScannedCount=${query.ScannedCount}`)

console.log('--- キーで引けない条件を Query に書く')
try {
  await db.send(
    new QueryCommand({
      TableName: TABLE,
      KeyConditionExpression: '#s = :status',
      ExpressionAttributeNames: { '#s': 'status' },
      ExpressionAttributeValues: { ':status': 'pending' },
    }),
  )
} catch (error) {
  console.log(errorLine(error))
}

console.log('--- Scan して、後から絞る')
const scan = await db.send(
  new ScanCommand({
    TableName: TABLE,
    FilterExpression: '#s = :status',
    ExpressionAttributeNames: { '#s': 'status' },
    ExpressionAttributeValues: { ':status': 'pending' },
  }),
)
console.log(
  `Count=${scan.Count} ScannedCount=${scan.ScannedCount} 続きの有無=${scan.LastEvaluatedKey !== undefined}`,
)

console.log('--- Query に FilterExpression を足しても、読む量は変わらない')
const filtered = await db.send(
  new QueryCommand({
    TableName: TABLE,
    KeyConditionExpression: 'PK = :pk AND begins_with(SK, :prefix)',
    FilterExpression: '#s = :status',
    ExpressionAttributeNames: { '#s': 'status' },
    ExpressionAttributeValues: {
      ':pk': 'USER#042',
      ':prefix': 'ORDER#',
      ':status': 'pending',
    },
  }),
)
console.log(`Count=${filtered.Count} ScannedCount=${filtered.ScannedCount}`)
