import { fork } from 'node:child_process'
import { once } from 'node:events'
import { rmSync } from 'node:fs'
import { DatabaseSync } from 'node:sqlite'

// 2つのプロセスが、同じ SQLite のファイルに 1,000回ずつ書く
const file = 'writers.db'
const role = process.argv[2]

if (role === 'writer') {
  const db = new DatabaseSync(file, { timeout: Number(process.argv[3]) })
  let errors = 0
  let message = ''
  for (let i = 0; i < 1000; i++) {
    try {
      db.exec('UPDATE counters SET n = n + 1 WHERE id = 1')
    } catch (error) {
      errors++
      message = (error as Error).message
    }
  }
  db.close()
  console.log(`  失敗 ${errors} 回 ${message}`)
} else {
  for (const timeout of [0, 5000]) {
    for (const suffix of ['', '-wal', '-shm']) rmSync(file + suffix, { force: true })
    const db = new DatabaseSync(file)
    db.exec('PRAGMA journal_mode = WAL')
    db.exec('CREATE TABLE counters (id INTEGER PRIMARY KEY, n INTEGER NOT NULL)')
    db.exec('INSERT INTO counters VALUES (1, 0)')

    console.log(`busy timeout = ${timeout} ms`)
    const writers = [1, 2].map(() =>
      fork(import.meta.filename, ['writer', String(timeout)]),
    )
    await Promise.all(writers.map((child) => once(child, 'exit')))
    console.log(`  n = ${db.prepare('SELECT n FROM counters').get()!.n}`)
    db.close()
  }
}
