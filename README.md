# database-internals-demos

Zenn の本「データベースを「ディスクの1ページ」から学ぶ」のデモです。

章ごとにフォルダがあり、フォルダ名は章の slug と同じです。各フォルダの `README.md` に実行の順番を書いています。

## 必要なもの

- Docker（`docker compose` が使えること）
- Node.js 26（TypeScript のスクリプトがある章だけ）

## 動かし方

```sh
cd <章のフォルダ>
docker compose up -d
docker compose exec db psql -U postgres -d app
```

終わったら、そのフォルダで片付けます。

```sh
docker compose down -v
```

PostgreSQL は 19.0 で確認しています。パスワードはデモ用の値です。本番では使わないでください。
