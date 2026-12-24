import { rmSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'

// 読んでから書くトランザクションの途中で、別の接続が書く
const file = 'snapshot.db'

type SqliteError = Error & { errcode?: number }

for (const begin of ['BEGIN', 'BEGIN IMMEDIATE']) {
  for (const suffix of ['', '-wal', '-shm']) rmSync(file + suffix, { force: true })
  const a = new DatabaseSync(file, { timeout: 1000 })
  a.exec('PRAGMA journal_mode = WAL')
  a.exec('CREATE TABLE counters (id INTEGER PRIMARY KEY, n INTEGER NOT NULL)')
  a.exec('INSERT INTO counters VALUES (1, 10)')
  const b = new DatabaseSync(file, { timeout: 1000 })

  const run = (name: 'A' | 'B', sql: string) => {
    const db = name === 'A' ? a : b
    console.log(`[${name}] ${sql}`)
    const started = performance.now()
    try {
      if (sql.startsWith('SELECT')) console.log(`  n=${db.prepare(sql).get()!.n}`)
      else db.exec(sql)
    } catch (error) {
      const e = error as SqliteError
      const waited = Math.round(performance.now() - started)
      console.log(`  エラー（errcode ${e.errcode}、${waited} ms 後）: ${e.message}`)
    }
  }

  const select = 'SELECT n FROM counters WHERE id = 1'
  console.log(`\n========== A: ${begin} ==========`)
  run('A', begin)
  run('A', select)
  run('B', 'UPDATE counters SET n = 20 WHERE id = 1')
  run('A', select)
  run('A', 'UPDATE counters SET n = 11 WHERE id = 1')
  run('A', 'COMMIT')
  run('B', select)
  a.close()
  b.close()
}
