// 制約違反を、エラーコードと制約の名前で見分ける
import pg from 'pg'

const config = {
  host: '127.0.0.1',
  user: 'postgres',
  password: 'postgres',
  database: 'app',
}

// 利用者に返すメッセージは、操作ごとに、制約の名前で持つ。
// 同じ外部キーでも、子を足すときと親を消すときでは意味が違う
type Messages = Record<string, string>

const register: Messages = { users_email_key: 'このメールアドレスは登録されています' }
const order: Messages = { orders_user_id_fkey: '利用者が見つかりません' }
const withdraw: Messages = { orders_user_id_fkey: '注文が残っているので退会できません' }
const buy: Messages = { products_stock_check: '在庫が足りません' }
const reserve: Messages = { reservations_no_overlap: 'その時間帯は予約されています' }

async function run(
  client: pg.Client,
  label: string,
  messages: Messages,
  sql: string,
): Promise<void> {
  try {
    await client.query(sql)
    console.log(`${label}: 成功`)
  } catch (error) {
    if (!(error instanceof pg.DatabaseError)) throw error
    // NOT NULL の違反（23502）は制約の名前がなく、列の名前が返る
    if (error.code === '23502') {
      console.log(`${label}: ${error.code} column=${error.column} → ${error.column} は必須です`)
      return
    }
    // 23505 unique / 23503 foreign key / 23514 check / 23P01 exclusion
    const message = messages[error.constraint ?? '']
    if (!message) throw error
    console.log(`${label}: ${error.code} ${error.constraint} → ${message}`)
  }
}

const a = new pg.Client(config)
const b = new pg.Client(config)
await a.connect()
await b.connect()

await run(a, '重複', register, "INSERT INTO users (email, name) VALUES ('alice@example.com', 'A2')")
await run(a, '利用者なし', order, 'INSERT INTO orders (user_id) VALUES (999)')
await run(a, '退会', withdraw, 'DELETE FROM users WHERE id = 1')
await run(a, '在庫なし', buy, 'UPDATE products SET stock = stock - 5 WHERE id = 2')
await run(a, '名前なし', register, "INSERT INTO users (email, name) VALUES ('bob@example.com', NULL)")

// 2つの接続が、同じ部屋の重なる時間帯を同時に予約する
const book = (from: string, to: string) =>
  `INSERT INTO reservations (room_id, during)
   VALUES (3, tstzrange('2026-12-26 ${from}+09', '2026-12-26 ${to}+09'))`
await Promise.all([
  run(a, '予約 A', reserve, book('10:00', '11:00')),
  run(b, '予約 B', reserve, book('10:30', '11:30')),
])

await a.end()
await b.end()
