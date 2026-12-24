# 第26章 複数台の整合性

PostgreSQL 19.0 で確認しています。プライマリ（`primary`、5432番）と待機系（`standby`、5433番）を起動し、このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T primary psql -U postgres -d app -f - < 01-setup.sql     # 注文1,000件
sh 02-status.sh                                                                 # どこまで送られ、再生されたか
sh 03-delay.sh                                                                  # 待機系を遅らせて古い値を読む（約15秒）
docker compose exec -T standby psql -U postgres -d app -f - < 04-read-only.sql # 待機系ではエラーになる操作
sh 05-wait-for-lsn.sh                                                           # 再生を待ってから読む
sh 06-sync.sh                                                                   # 同期にして待機系を止める
```

`primary-init.sh` は、プライマリの初回の起動で、レプリケーション用のユーザーと `pg_hba.conf` の行を足します。パスワードはデモ用の値で、本番では使いません。

`06-sync.sh` は、このフォルダの `standby` コンテナを一度止めて、起動し直します。

LSN は、実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
