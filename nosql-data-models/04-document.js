// mongosh で流す。注文と明細を、1つのドキュメントにまとめる
db.orders.drop()
db.products.drop()

db.products.insertMany([
  { _id: 1, name: 'keyboard', price: 9800 },
  { _id: 2, name: 'mouse', price: 3200 },
])

db.orders.insertOne({
  _id: 1,
  userId: 42,
  status: 'paid',
  items: [
    { productId: 1, name: 'keyboard', unitPrice: 9800, quantity: 1 },
    { productId: 2, name: 'mouse', unitPrice: 3200, quantity: 2 },
  ],
})

print('--- 注文を1件取る')
printjson(db.orders.findOne({ _id: 1 }))

print('--- 存在しない利用者と商品を指す注文も、入る')
printjson(
  db.orders.insertOne({
    _id: 2,
    userId: 999999,
    items: [{ productId: 999999, quantity: 1 }],
  }),
)

print('--- 型が違う値も、入る')
printjson(db.orders.insertOne({ _id: 3, userId: 'forty-two', items: 'なし' }))
