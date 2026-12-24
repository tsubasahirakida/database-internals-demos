# 第4章 WAL

PostgreSQL 19.0 で確認しています。このフォルダで順に実行します。

```sh
docker compose up -d --wait
docker compose exec -T db psql -U postgres -d app -f - < 01-setup.sql       # 商品10万行
sh 02-waldump.sh                                                             # UPDATE で WAL に何が書かれるか
sh 03-crash.sh                                                               # 強制終了して復旧させる
docker compose exec -T db psql -U postgres -d app -f - < 04-after-crash.sql # ページに残った行の状態
sh 06-sync-commit.sh                                                         # synchronous_commit の on と off
```

`03-crash.sh` は、このフォルダのコンテナ（`db`）だけを強制終了します。

時間、LSN、トランザクションの番号は、環境や実行のたびに変わります。

## 片付け

```sh
docker compose down -v
```
