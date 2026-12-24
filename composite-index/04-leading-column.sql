SET timezone = 'Asia/Tokyo';

-- 1) 先頭の列の値が4種類：(status, user_id)
CREATE INDEX orders_status_user_idx ON orders (status, user_id);
ANALYZE orders;

SELECT * FROM orders WHERE user_id = 42 \g /dev/null
\echo '--- (status, user_id) に user_id だけ'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;

SELECT * FROM orders WHERE status = 'cancelled' AND user_id = 42 \g /dev/null
\echo '--- (status, user_id) に2列とも'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE status = 'cancelled' AND user_id = 42;

DROP INDEX orders_status_user_idx;

-- 2) 順番を逆に：(user_id, status)
CREATE INDEX orders_user_status_idx ON orders (user_id, status);
ANALYZE orders;

SELECT * FROM orders WHERE status = 'cancelled' AND user_id = 42 \g /dev/null
\echo '--- (user_id, status) に2列とも'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE status = 'cancelled' AND user_id = 42;

DROP INDEX orders_user_status_idx;

-- 3) 先頭の列の値がすべて違う：(created_at, user_id)
CREATE INDEX orders_created_user_idx ON orders (created_at, user_id);
ANALYZE orders;

SELECT * FROM orders WHERE user_id = 42 \g /dev/null
\echo '--- (created_at, user_id) に user_id だけ'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;

\echo '--- 順次読みを禁止して、インデックスを使わせる（確認用）'
SET enable_seqscan = off;
SELECT * FROM orders WHERE user_id = 42 \g /dev/null
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;
RESET enable_seqscan;

\echo '--- プランナの見積もり（順次読み / インデックス）'
EXPLAIN SELECT * FROM orders WHERE user_id = 42;
SET enable_seqscan = off;
EXPLAIN SELECT * FROM orders WHERE user_id = 42;
RESET enable_seqscan;

DROP INDEX orders_created_user_idx;
