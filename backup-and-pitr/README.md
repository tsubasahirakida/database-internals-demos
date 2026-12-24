# 第29章 バックアップと復旧

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql  # 注文100万行
sh 02-pg-dump.sh       # pg_dump と、1テーブルだけの復元
sh 03-base-backup.sh   # pg_basebackup
sh 04-accident.sh      # 時刻を控えて、WHERE のない DELETE
sh 05-restore.sh       # 別のコンテナ（5433）に、指定の時刻まで復旧
sh 06-check.sh         # 復旧先の確認（paused の状態）
sh 07-copy-back.sh     # 消えた行だけを本番に戻す
sh 08-promote.sh       # 復旧先を書き込めるようにする（タイムライン 2）
```

`target-time.txt` は `04-accident.sh` が書き出します。やり直すときは `docker compose --profile restore down -v` で消してから、最初から実行します。

## 片付け

```sh
docker compose --profile restore down -v
```
