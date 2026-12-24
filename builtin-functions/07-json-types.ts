// 列で受け取る場合と、JSON の中で受け取る場合で、型が変わる
import pg from 'pg'

const client = new pg.Client({
  host: '127.0.0.1',
  port: Number(process.env.PGPORT ?? 5432),
  user: 'postgres',
  password: 'postgres',
  database: 'app',
})

await client.connect()

const { rows } = await client.query(`
  SELECT o.id,
         o.created_at,
         jsonb_build_object('id', o.id, 'created_at', o.created_at) AS as_json
  FROM orders AS o
  WHERE o.id = 1
`)

const row = rows[0]
console.log('列        :', typeof row.id, row.id, '/', row.created_at.constructor.name)
console.log(
  'JSON の中 :',
  typeof row.as_json.id,
  row.as_json.id,
  '/',
  row.as_json.created_at.constructor.name,
  row.as_json.created_at,
)

// JavaScript の number で正確に表せない大きさの bigint
const big = await client.query(`
  SELECT 9007199254740993::bigint AS n,
         jsonb_build_object('n', 9007199254740993::bigint) AS j,
         jsonb_build_object('n', 9007199254740993::bigint::text) AS s
`)
console.log('列        :', big.rows[0].n)
console.log('JSON の中 :', big.rows[0].j.n)
console.log('text にする:', big.rows[0].s.n)

await client.end()
