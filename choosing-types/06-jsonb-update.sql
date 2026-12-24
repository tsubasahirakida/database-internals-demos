-- 1項目の更新：列と JSONB で、WAL の量を比べる
SELECT setseed(0.42);

-- 後で pg_waldump で読めるように、WAL のファイルを残しておく
ALTER SYSTEM SET wal_keep_size = '256MB';
SELECT pg_reload_conf();

-- price は列にも、doc の中にも持つ。description は圧縮しにくい約 10kB の文字列
CREATE TABLE catalog (
  id bigint PRIMARY KEY,
  price integer NOT NULL,
  doc jsonb NOT NULL
);
INSERT INTO catalog
SELECT g, 100,
       jsonb_build_object(
         'price', 100,
         'description',
         (SELECT string_agg(md5(random()::text), '')
          FROM generate_series(1, 320)
          WHERE g > 0))
FROM generate_series(1, 1000) AS g;

VACUUM ANALYZE catalog;

SELECT pg_column_size(doc) AS doc_bytes FROM catalog WHERE id = 1;

\echo '--- 列 price を 1000 行更新'
CHECKPOINT;
SELECT pg_current_wal_lsn() AS before \gset
UPDATE catalog SET price = price + 1;
SELECT pg_current_wal_lsn() AS after \gset
SELECT pg_size_pretty(pg_wal_lsn_diff(:'after', :'before')) AS wal_column, :'before' AS from_lsn, :'after' AS to_lsn;

\echo '--- doc の中の price を 1000 行更新'
CHECKPOINT;
SELECT pg_current_wal_lsn() AS before \gset
UPDATE catalog SET doc = jsonb_set(doc, '{price}', to_jsonb((doc ->> 'price')::integer + 1));
SELECT pg_current_wal_lsn() AS after \gset
SELECT pg_size_pretty(pg_wal_lsn_diff(:'after', :'before')) AS wal_jsonb, :'before' AS from_lsn, :'after' AS to_lsn;

\echo '--- 小さい doc（行の中に収まる）でも同じ2つを比べる'
CREATE TABLE catalog_small (
  id bigint PRIMARY KEY,
  price integer NOT NULL,
  doc jsonb NOT NULL
);
INSERT INTO catalog_small
SELECT g, 100, jsonb_build_object('price', 100, 'description', repeat('a', 100))
FROM generate_series(1, 1000) AS g;
VACUUM ANALYZE catalog_small;

CHECKPOINT;
SELECT pg_current_wal_lsn() AS before \gset
UPDATE catalog_small SET price = price + 1;
SELECT pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), :'before')) AS wal_column;

VACUUM (FULL) catalog_small;

CHECKPOINT;
SELECT pg_current_wal_lsn() AS before \gset
UPDATE catalog_small SET doc = jsonb_set(doc, '{price}', to_jsonb((doc ->> 'price')::integer + 1));
SELECT pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), :'before')) AS wal_jsonb;
