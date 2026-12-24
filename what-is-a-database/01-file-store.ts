import { readFile, writeFile } from 'node:fs/promises'

const path = 'counter.json'

for (let i = 0; i < 1000; i++) {
  const data: { n: number } = JSON.parse(await readFile(path, 'utf8'))
  data.n += 1
  await writeFile(path, JSON.stringify(data))
}
