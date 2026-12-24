-- 同じ 10万行のテーブルを3つ作る
DROP TABLE IF EXISTS hot_full, hot_room, hot_indexed;

CREATE TABLE hot_full (LIKE orders);                          -- ページは詰まっている
CREATE TABLE hot_room (LIKE orders) WITH (fillfactor = 80);   -- 2割の空き
CREATE TABLE hot_indexed (LIKE orders) WITH (fillfactor = 80);

INSERT INTO hot_full SELECT * FROM orders WHERE id <= 100000;
INSERT INTO hot_room SELECT * FROM orders WHERE id <= 100000;
INSERT INTO hot_indexed SELECT * FROM orders WHERE id <= 100000;

CREATE INDEX ON hot_full (user_id);
CREATE INDEX ON hot_room (user_id);
CREATE INDEX ON hot_indexed (user_id);
CREATE INDEX ON hot_indexed (status);   -- 更新する列にもインデックス

VACUUM ANALYZE hot_full, hot_room, hot_indexed;
CHECKPOINT;

-- 1万行の status を更新する
\echo '--- hot_full'
EXPLAIN (ANALYZE, WAL, BUFFERS OFF, COSTS OFF, TIMING OFF)
UPDATE hot_full SET status = 'refunded' WHERE id % 10 = 0;
\echo '--- hot_room'
EXPLAIN (ANALYZE, WAL, BUFFERS OFF, COSTS OFF, TIMING OFF)
UPDATE hot_room SET status = 'refunded' WHERE id % 10 = 0;
\echo '--- hot_indexed'
EXPLAIN (ANALYZE, WAL, BUFFERS OFF, COSTS OFF, TIMING OFF)
UPDATE hot_indexed SET status = 'refunded' WHERE id % 10 = 0;

SELECT pg_stat_force_next_flush();

SELECT relname, n_tup_upd, n_tup_hot_upd
FROM pg_stat_user_tables
WHERE relname LIKE 'hot\_%'
ORDER BY relname;

DROP TABLE hot_full, hot_room, hot_indexed;
