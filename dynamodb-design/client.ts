import { DynamoDBClient } from '@aws-sdk/client-dynamodb'
import { DynamoDBDocumentClient } from '@aws-sdk/lib-dynamodb'

// 手元の DynamoDB Local だけにつなぐ。認証情報はダミーで、AWS には接続しない
export const raw = new DynamoDBClient({
  endpoint: `http://127.0.0.1:${process.env.DYNAMODB_PORT ?? 8000}`,
  region: 'ap-northeast-1',
  credentials: { accessKeyId: 'dummy', secretAccessKey: 'dummy' },
})

export const db = DynamoDBDocumentClient.from(raw)

export const TABLE = 'shop'

export function errorLine(error: unknown): string {
  const e = error as Error
  return `${e.name}: ${e.message}`
}
