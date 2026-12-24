import { setTimeout as sleep } from 'node:timers/promises'
import { connect, errorLine, type Kind } from './db.ts'

// 2つの接続（セッション A と B）に、決まった順で SQL を送る。
// 1秒たっても返らない SQL は「待っている」と表示して、次の手順へ進む
export async function openSessions(kind: Kind) {
  const sessions = { A: await connect(kind), B: await connect(kind) }
  const waiting: Partial<Record<'A' | 'B', Promise<string>>> = {}

  const run = async (name: 'A' | 'B', sql: string) => {
    console.log(`\n[${name}] ${sql}`)
    const done = sessions[name].query(sql).catch(errorLine)
    const result = await Promise.race([done, sleep(1000, undefined)])
    if (result === undefined) {
      console.log('（1秒たっても返らない。待っている）')
      waiting[name] = done
    } else {
      console.log(result)
    }
  }

  const resume = async (name: 'A' | 'B') => {
    console.log(`\n[${name}] 待っていた SQL の結果`)
    console.log(await waiting[name])
  }

  const close = async () => {
    await sessions.A.end()
    await sessions.B.end()
  }

  return { run, resume, close }
}
