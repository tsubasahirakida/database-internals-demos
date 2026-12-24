-- BRIN を作った後に追加した、要約されていない範囲は検索でどうなるか
DROP TABLE IF EXISTS b;
CREATE TABLE b (id bigint, pad text) WITH (autovacuum_enabled = off);
INSERT INTO b SELECT n, repeat('x', 100) FROM generate_series(1, 100000) AS n;
CREATE INDEX b_brin ON b USING brin (id) WITH (pages_per_range = 16);
VACUUM ANALYZE b;

SET enable_seqscan = off;
SET max_parallel_workers_per_gather = 0;

SELECT pg_relation_size('b') / 8192 AS pages;

\echo '--- 追加する前'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM b WHERE id <= 100;

INSERT INTO b SELECT n, repeat('x', 100) FROM generate_series(100001, 200000) AS n;

SELECT pg_relation_size('b') / 8192 AS pages;

\echo '--- 10万行を追加した後（VACUUM なし）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM b WHERE id <= 100;

\echo '--- 同じ検索をもう一度'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM b WHERE id <= 100;

VACUUM b;

\echo '--- VACUUM の後'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF) SELECT count(*) FROM b WHERE id <= 100;

DROP TABLE b;
