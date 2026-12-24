# 第1章 DB とは何か

PostgreSQL 19.0、Node.js 26.15.1、pg 8.23.1 で、macOS 上で確認しています。

このフォルダで順に実行します。

## 1. ファイルに保存するカウンタ

```sh
npm install
sh run-file.sh 01-file-store.ts         # 片方のプロセスが SyntaxError で止まる
sh run-file.sh 02-file-store-rename.ts  # 止まらないが、2000 にならない
```

## 2. PostgreSQL に保存するカウンタ

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 03-setup.sql
sh run-db.sh 04-atomic-update.ts     # 2000 になる
sh run-db.sh 05-read-then-write.ts   # 2000 にならない
sh run-db.sh 05b-read-then-write-tx.ts  # BEGIN と COMMIT で囲んでも 2000 にならない
```

2000 にならないときの値は、実行のたびに変わります。

## 3. データの置き場所

```sh
docker compose exec -T db psql -U postgres -d app -f - < 03-setup.sql
docker compose exec -T db psql -U postgres -d app -f - < 06-where-is-data.sql
```

表示された `data_directory` と `pg_relation_filepath` をつなげたものが、テーブルのファイルです（番号は環境で変わります）。

```sh
docker compose exec db ls -l /var/lib/postgresql/19/docker/base/16384/<番号>
```

## 4. 制約

```sh
docker compose exec -T db psql -U postgres -d app -f - < 07-constraint.sql  # エラーになるのが正しい
```

## 片付け

```sh
docker compose down -v
```
