import { readFile, rename, writeFile } from 'node:fs/promises'

const path = 'counter.json'
const tmp = `${path}.${process.pid}.tmp`

for (let i = 0; i < 1000; i++) {
  const data: { n: number } = JSON.parse(await readFile(path, 'utf8'))
  data.n += 1
  // 別のファイルに全部書いてから、名前を付け替えて置き換える
  await writeFile(tmp, JSON.stringify(data))
  await rename(tmp, path)
}
