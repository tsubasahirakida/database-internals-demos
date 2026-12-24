CREATE INDEX orders_status_idx ON orders (status);
ANALYZE orders;

-- paid は全体の約60%
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE status = 'paid';

-- cancelled は約3%
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE status = 'cancelled';

-- 参考：順に読むのを禁止して、paid をインデックスで読ませる
SET enable_seqscan = off;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE status = 'paid';

-- プランナの見積もり（cost）を比べる
RESET enable_seqscan;
EXPLAIN SELECT * FROM orders WHERE status = 'paid';
SET enable_seqscan = off;
EXPLAIN SELECT * FROM orders WHERE status = 'paid';

-- Bitmap Scan も禁止して、行を1件ずつたどる Index Scan の見積もりを見る
SET enable_bitmapscan = off;
EXPLAIN SELECT * FROM orders WHERE status = 'paid';
