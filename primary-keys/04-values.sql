-- UUID の中身と、持ち方の大きさ、IDENTITY の動き
\echo '--- v7 からは作成時刻が取り出せる。v4 は NULL'
SELECT v7, uuid_extract_timestamp(v7) AS v7_time,
       uuid_extract_timestamp(uuidv4()) AS v4_time
FROM (SELECT uuidv7() AS v7) AS s;

\echo '--- uuid 型と text で持った場合の大きさ'
DROP TABLE IF EXISTS ids_uuid, ids_text;
CREATE TABLE ids_uuid (id uuid PRIMARY KEY);
CREATE TABLE ids_text (id text PRIMARY KEY);
INSERT INTO ids_uuid SELECT uuidv7() FROM generate_series(1, 1000000);
INSERT INTO ids_text SELECT id::text FROM ids_uuid ORDER BY id;
SELECT pg_size_pretty(pg_relation_size('ids_uuid')) AS uuid_table,
       pg_size_pretty(pg_relation_size('ids_uuid_pkey')) AS uuid_index,
       pg_size_pretty(pg_relation_size('ids_text')) AS text_table,
       pg_size_pretty(pg_relation_size('ids_text_pkey')) AS text_index;

\echo '--- GENERATED ALWAYS は、値を指定した INSERT を断る'
DROP TABLE IF EXISTS tickets;
CREATE TABLE tickets (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title text NOT NULL
);
INSERT INTO tickets (id, title) VALUES (1, 'a');

\echo '--- OVERRIDING SYSTEM VALUE で無理に入れると、番号は進まない'
INSERT INTO tickets (id, title) OVERRIDING SYSTEM VALUE VALUES (1, 'imported');
INSERT INTO tickets (title) VALUES ('next');

\echo '--- 取り込んだ後は、シーケンスを最大値まで進める'
SELECT setval(pg_get_serial_sequence('tickets', 'id'), (SELECT max(id) FROM tickets));
INSERT INTO tickets (title) VALUES ('next') RETURNING id;
