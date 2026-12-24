-- bookings を写したテーブルに、インデックスを1種類だけ作り、1万行を追加する
-- :kind は none / btree / hash / brin / gist のどれか
-- btree、hash、brin は開始時刻の式 lower(during) に作る
DROP TABLE IF EXISTS w;
CREATE TABLE w (LIKE bookings);
INSERT INTO w SELECT * FROM bookings;

SELECT :'kind' = 'btree' AS is_btree, :'kind' = 'hash' AS is_hash,
       :'kind' = 'brin' AS is_brin, :'kind' = 'gist' AS is_gist \gset

\if :is_btree
CREATE INDEX w_idx ON w (lower(during));
\endif
\if :is_hash
CREATE INDEX w_idx ON w USING hash (lower(during));
\endif
\if :is_brin
CREATE INDEX w_idx ON w USING brin (lower(during));
\endif
\if :is_gist
CREATE INDEX w_idx ON w USING gist (during);
\endif

VACUUM ANALYZE w;
CHECKPOINT;

SELECT setseed(0.42);

EXPLAIN (ANALYZE, WAL, BUFFERS OFF, COSTS OFF, TIMING OFF)
INSERT INTO w
SELECT 100000 + n, tstzrange(s, s + interval '1 hour')
FROM (
  SELECT n, timestamptz '2025-01-01 00:00+09' + random() * interval '365 days' AS s
  FROM generate_series(1, 10000) AS n
) AS t;

DROP TABLE w;
