// mongosh で流す。インデックスの有無で、読むドキュメントの数を比べる
db.big_orders.drop()

const batch = []
for (let i = 1; i <= 100000; i++) {
  batch.push({
    _id: i,
    userId: i % 1000,
    items: [{ productId: i % 500, quantity: 1 }],
  })
}
db.big_orders.insertMany(batch)

function show(label, filter) {
  const stats = db.big_orders.find(filter).explain('executionStats')
  const s = stats.executionStats
  const plan = stats.queryPlanner.winningPlan
  const stages = []
  for (let p = plan; p; p = p.inputStage) stages.push(p.stage)
  print(
    `${label}: ${stages.join(' <- ')} / 返した件数 ${s.nReturned}` +
      ` / 読んだキー ${s.totalKeysExamined} / 読んだドキュメント ${s.totalDocsExamined}`,
  )
}

show('userId（インデックスなし）', { userId: 42 })
db.big_orders.createIndex({ userId: 1 })
show('userId（インデックスあり）', { userId: 42 })

// 後から思いついた条件：ある商品を含む注文
show('items.productId（インデックスなし）', { 'items.productId': 7 })
db.big_orders.createIndex({ 'items.productId': 1 })
show('items.productId（インデックスあり）', { 'items.productId': 7 })
