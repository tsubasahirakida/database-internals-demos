import { connect, type Kind } from './db.ts'
import { openSessions } from './sessions.ts'

// 「まだない行を FOR UPDATE で確かめてから INSERT する」を2つ同時に流す
async function reset(kind: Kind) {
  const c = await connect(kind)
  await c.query('DROP TABLE IF EXISTS coupon_uses')
  await c.query('CREATE TABLE coupon_uses (user_id INTEGER PRIMARY KEY)')
  // 利用者 10 と 20 は使用済み
  await c.query('INSERT INTO coupon_uses VALUES (10), (20)')
  await c.end()
}

const cases = [
  { kind: 'mysql', level: 'REPEATABLE READ' },
  { kind: 'mysql', level: 'READ COMMITTED' },
  { kind: 'postgres', level: 'REPEATABLE READ' },
] as const

for (const { kind, level } of cases) {
  console.log(`\n========== ${kind} / ${level} ==========`)
  await reset(kind)
  const s = await openSessions(kind)
  for (const name of ['A', 'B'] as const) {
    if (kind === 'mysql') {
      await s.run(name, `SET SESSION TRANSACTION ISOLATION LEVEL ${level}`)
      await s.run(name, 'START TRANSACTION')
    } else {
      await s.run(name, `BEGIN ISOLATION LEVEL ${level}`)
    }
  }
  await s.run('A', 'SELECT * FROM coupon_uses WHERE user_id = 15 FOR UPDATE')
  await s.run('B', 'SELECT * FROM coupon_uses WHERE user_id = 16 FOR UPDATE')

  // どの場所にロックがあるかを、3つ目の接続から見る
  if (kind === 'mysql') {
    const watcher = await connect('mysql')
    console.log('\n[確認] performance_schema.data_locks の行ロック')
    console.log(
      await watcher.query(
        `SELECT LOCK_MODE AS mode, LOCK_STATUS AS status, LOCK_DATA AS data
         FROM performance_schema.data_locks
         WHERE OBJECT_NAME = 'coupon_uses' AND LOCK_TYPE = 'RECORD'
         ORDER BY ENGINE_TRANSACTION_ID`,
      ),
    )
    await watcher.end()
  }

  await s.run('A', 'INSERT INTO coupon_uses VALUES (15)')
  await s.run('B', 'INSERT INTO coupon_uses VALUES (16)')
  if (kind === 'mysql' && level === 'REPEATABLE READ') await s.resume('A')
  await s.run('A', 'COMMIT')
  await s.run('B', 'COMMIT')
  await s.run('A', 'SELECT * FROM coupon_uses ORDER BY user_id')
  await s.close()
}
