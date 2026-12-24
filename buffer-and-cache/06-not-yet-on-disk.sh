#!/bin/sh
# INSERT した直後と CHECKPOINT の後で、データファイルに文字列があるかを調べる
cd "$(dirname "$0")" || exit 1
psql() { docker compose exec -T db psql -U postgres -d app -At "$@"; }

psql -c 'CHECKPOINT' >/dev/null
psql -c "INSERT INTO products (name, category, price, stock) VALUES ('buffer-demo-marker', 'kitchen', 1, 1)" >/dev/null
file="$(psql -c "SELECT current_setting('data_directory') || '/' || pg_relation_filepath('products')")"

echo "--- INSERT の直後"
docker compose exec -T db grep -c 'buffer-demo-marker' "$file"

psql -c 'CHECKPOINT' >/dev/null

echo "--- CHECKPOINT の後"
docker compose exec -T db grep -c 'buffer-demo-marker' "$file"
