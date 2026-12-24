-- 100万行が入った状態で、さらに1万行を足す。何ページ書き換え、WAL がどれだけ増えるか
\echo '--- bigint'
CHECKPOINT;
EXPLAIN (ANALYZE, BUFFERS, WAL, COSTS OFF, TIMING OFF, SUMMARY OFF)
INSERT INTO orders_int (user_id) SELECT g FROM generate_series(1, 10000) AS g;

\echo '--- uuidv4'
CHECKPOINT;
EXPLAIN (ANALYZE, BUFFERS, WAL, COSTS OFF, TIMING OFF, SUMMARY OFF)
INSERT INTO orders_v4 (user_id) SELECT g FROM generate_series(1, 10000) AS g;

\echo '--- uuidv7'
CHECKPOINT;
EXPLAIN (ANALYZE, BUFFERS, WAL, COSTS OFF, TIMING OFF, SUMMARY OFF)
INSERT INTO orders_v7 (user_id) SELECT g FROM generate_series(1, 10000) AS g;
