\echo '--- ROLLBACK で囲む'
BEGIN;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF)
UPDATE orders SET status = 'cancelled' WHERE user_id = 42 AND status <> 'cancelled';
SELECT count(*) AS cancelled FROM orders WHERE user_id = 42 AND status = 'cancelled';
ROLLBACK;
SELECT count(*) AS cancelled FROM orders WHERE user_id = 42 AND status = 'cancelled';
