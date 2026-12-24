-- 主キーの型だけを変えた3つのテーブルに、100万行を入れる
CREATE EXTENSION IF NOT EXISTS pgstattuple;

DROP TABLE IF EXISTS orders_int, orders_v4, orders_v7;

CREATE TABLE orders_int (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
) WITH (autovacuum_enabled = false);

CREATE TABLE orders_v4 (
  id uuid DEFAULT uuidv4() PRIMARY KEY,
  user_id integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
) WITH (autovacuum_enabled = false);

CREATE TABLE orders_v7 (
  id uuid DEFAULT uuidv7() PRIMARY KEY,
  user_id integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
) WITH (autovacuum_enabled = false);

\timing on

\echo '--- bigint'
CHECKPOINT;
SELECT pg_current_wal_lsn() AS before \gset
INSERT INTO orders_int (user_id) SELECT g % 10000 FROM generate_series(1, 1000000) AS g;
SELECT pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), :'before')) AS wal_int;

\echo '--- uuidv4'
CHECKPOINT;
SELECT pg_current_wal_lsn() AS before \gset
INSERT INTO orders_v4 (user_id) SELECT g % 10000 FROM generate_series(1, 1000000) AS g;
SELECT pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), :'before')) AS wal_v4;

\echo '--- uuidv7'
CHECKPOINT;
SELECT pg_current_wal_lsn() AS before \gset
INSERT INTO orders_v7 (user_id) SELECT g % 10000 FROM generate_series(1, 1000000) AS g;
SELECT pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), :'before')) AS wal_v7;

\timing off
