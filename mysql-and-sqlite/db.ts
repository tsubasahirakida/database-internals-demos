import { createConnection } from 'mysql2/promise'
import { Client } from 'pg'

// MySQL と PostgreSQL を同じ形で扱うための小さな接続
export type Kind = 'mysql' | 'postgres'

export type Conn = {
  query: (sql: string) => Promise<string>
  end: () => Promise<void>
}

// 結果を「列=値」の1行にする
const show = (rows: object[]) =>
  rows.length === 0
    ? '(0 行)'
    : rows
        .map((row) =>
          Object.entries(row)
            .map(([key, value]) => `${key}=${value}`)
            .join(' '),
        )
        .join('\n')

export async function connect(kind: Kind): Promise<Conn> {
  if (kind === 'mysql') {
    const c = await createConnection({
      host: '127.0.0.1',
      port: Number(process.env.MYSQL_PORT ?? 3306),
      user: 'root',
      password: 'mysql',
      database: 'app',
    })
    return {
      query: async (sql) => {
        const [result] = await c.query(sql)
        return Array.isArray(result) ? show(result as object[]) : 'OK'
      },
      end: () => c.end(),
    }
  }
  const c = new Client({
    host: '127.0.0.1',
    port: Number(process.env.PGPORT ?? 5432),
    user: 'postgres',
    password: 'postgres',
    database: 'app',
  })
  await c.connect()
  return {
    query: async (sql) => {
      const result = await c.query(sql)
      // 中止されたトランザクションの COMMIT は、command が ROLLBACK になる
      return result.command === 'SELECT' ? show(result.rows) : result.command
    },
    end: () => c.end(),
  }
}

// ドライバが返すエラーを、番号と SQLSTATE 付きの1行にする
export function errorLine(error: unknown): string {
  const e = error as {
    errno?: number
    sqlState?: string
    code?: string
    message: string
  }
  if (e.sqlState) return `ERROR ${e.errno} (${e.sqlState}): ${e.message}`
  return `ERROR ${e.code}: ${e.message}`
}
