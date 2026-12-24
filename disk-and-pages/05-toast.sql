DROP TABLE IF EXISTS notes;

CREATE TABLE notes (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  body text NOT NULL
);

SELECT setseed(0.42);

-- 同じ文字のくり返し（よく圧縮できる）
INSERT INTO notes (body) VALUES (repeat('a', 10000));

-- 乱数に近い文字列（圧縮しにくい）
INSERT INTO notes (body)
SELECT string_agg(md5(random()::text), '')
FROM generate_series(1, 313);

SELECT
  id,
  octet_length(body) AS original_bytes,
  pg_column_size(body) AS stored_bytes,
  pg_column_compression(body) AS compression
FROM notes
ORDER BY id;

-- この表の TOAST テーブル
SELECT reltoastrelid::regclass AS toast_table
FROM pg_class
WHERE oid = 'notes'::regclass \gset

SELECT chunk_id, count(*) AS chunks, sum(octet_length(chunk_data)) AS bytes
FROM :toast_table
GROUP BY chunk_id;

SELECT
  pg_relation_size('notes') AS main_bytes,
  pg_relation_size(:'toast_table') AS toast_bytes;
