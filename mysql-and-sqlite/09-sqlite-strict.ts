import { DatabaseSync } from 'node:sqlite'

// 型を書いた列に、違う型の値を入れる
const db = new DatabaseSync(':memory:')
db.exec('CREATE TABLE loose (quantity INTEGER)')
db.exec('CREATE TABLE strict_items (quantity INTEGER) STRICT')

for (const table of ['loose', 'strict_items']) {
  for (const value of ['3', 'たくさん']) {
    console.log(`INSERT INTO ${table} VALUES ('${value}')`)
    try {
      db.prepare(`INSERT INTO ${table} VALUES (?)`).run(value)
    } catch (error) {
      console.log(`  エラー: ${(error as Error).message}`)
    }
  }
  const rows = db
    .prepare(`SELECT quantity, typeof(quantity) AS type FROM ${table}`)
    .all()
  for (const row of rows) console.log(`  -> ${row.quantity} (${row.type})`)
}

console.log(db.prepare('SELECT sqlite_version() AS v').get()!.v)
db.close()
