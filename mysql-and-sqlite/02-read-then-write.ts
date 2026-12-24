import { connect, type Kind } from './db.ts'
import { openSessions } from './sessions.ts'

// 第13章の 03 と同じ順番を、MySQL と PostgreSQL の Repeatable Read で流す
async function reset(kind: Kind) {
  const c = await connect(kind)
  await c.query('DROP TABLE IF EXISTS counters')
  await c.query('CREATE TABLE counters (id INTEGER PRIMARY KEY, n INTEGER NOT NULL)')
  await c.query('INSERT INTO counters VALUES (1, 10)')
  await c.end()
}

const select = 'SELECT n FROM counters WHERE id = 1'
const begin = {
  // MySQL は既定が Repeatable Read。PostgreSQL は指定する
  mysql: 'START TRANSACTION',
  postgres: 'BEGIN ISOLATION LEVEL REPEATABLE READ',
}

for (const kind of ['mysql', 'postgres'] as const) {
  console.log(`\n========== ${kind}：読んだ値から計算して書く ==========`)
  await reset(kind)
  const s = await openSessions(kind)
  await s.run('A', begin[kind])
  await s.run('B', begin[kind])
  await s.run('A', select)
  await s.run('B', select)
  await s.run('A', 'UPDATE counters SET n = 11 WHERE id = 1')
  await s.run('B', 'UPDATE counters SET n = 11 WHERE id = 1')
  await s.run('A', 'COMMIT')
  await s.resume('B')
  await s.run('B', 'COMMIT')
  await s.run('A', select)

  console.log(`\n========== ${kind}：読んだ後に、ほかが確定する ==========`)
  await reset(kind)
  await s.run('A', begin[kind])
  await s.run('A', select)
  await s.run('B', 'UPDATE counters SET n = 20 WHERE id = 1')
  await s.run('A', select)
  await s.run('A', 'UPDATE counters SET n = n + 1 WHERE id = 1')
  await s.run('A', select)
  await s.run('A', 'COMMIT')
  await s.run('A', select)
  await s.close()
}
