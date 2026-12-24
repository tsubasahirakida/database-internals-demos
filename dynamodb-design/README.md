# dynamodb-design

第25章「DynamoDB」のデモです。DynamoDB Local 3.3.2、Node.js 26.15.1、AWS SDK for JavaScript v3（3.1197.0）で確認しています。

接続先は手元の DynamoDB Local だけです。認証情報はコードに書いたダミーの値で、AWS には接続しません。

```sh
docker compose up -d --wait
npm install
node 01-setup.ts       # テーブルを作り、データを入れる（最初に必ず）
node 02-query.ts
node 03-scan.ts
node 04-gsi.ts         # GSI を足すので、やり直すときは 01 から
node 05-condition.ts
node 06-transaction.ts
docker compose down -v
```

ポートは環境変数 `DYNAMODB_PORT` で変えられます。
