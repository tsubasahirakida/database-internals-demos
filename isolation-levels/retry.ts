import { Client, DatabaseError } from 'pg'

// 直列化の失敗とデッドロックは、トランザクションを最初からやり直す
const retryable = new Set(['40001', '40P01'])

export async function inTransaction<T>(
  client: Client,
  level: 'READ COMMITTED' | 'REPEATABLE READ' | 'SERIALIZABLE',
  work: () => Promise<T>,
  maxAttempts = 10,
): Promise<{ result: T; attempts: number }> {
  for (let attempt = 1; ; attempt++) {
    try {
      await client.query(`BEGIN ISOLATION LEVEL ${level}`)
      // 読み取り、判断、書き込みは、すべてこの中で行う
      const result = await work()
      await client.query('COMMIT')
      return { result, attempts: attempt }
    } catch (error) {
      // 接続が切れた場合のエラーは、ここでは扱わない（別に扱う）
      await client.query('ROLLBACK')
      const code = error instanceof DatabaseError ? error.code : undefined
      if (code === undefined || !retryable.has(code)) throw error
      if (attempt >= maxAttempts) throw error
      // 同じ相手と何度もぶつからないように、少し間を空ける
      await new Promise((resolve) => setTimeout(resolve, Math.random() * 10 * attempt))
    }
  }
}
