-- インデックスの本数を変えて、10万行の INSERT を比べる
-- :n は 0、1、5 のどれか。psql の -v n=0 のように渡す
DROP TABLE IF EXISTS w;
CREATE TABLE w (LIKE orders);
INSERT INTO w SELECT * FROM orders;

\if :n1
CREATE INDEX ON w (user_id);
\endif
\if :n5
CREATE INDEX ON w (user_id);
CREATE INDEX ON w (status);
CREATE INDEX ON w (created_at);
CREATE INDEX ON w (user_id, created_at);
CREATE INDEX ON w (status, created_at);
\endif

VACUUM ANALYZE w;
CHECKPOINT;

SELECT setseed(0.42);

EXPLAIN (ANALYZE, WAL, BUFFERS OFF, COSTS OFF, TIMING OFF)
INSERT INTO w
SELECT
  1000000 + n,
  1 + (random() * 9999)::integer,
  'pending',
  timestamptz '2025-12-15 00:00+09' + n * interval '30 seconds'
FROM generate_series(1, 100000) AS n;

DROP TABLE w;
