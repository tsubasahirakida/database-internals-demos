SET timezone = 'Asia/Tokyo';

CREATE INDEX orders_created_at_idx ON orders (created_at);
ANALYZE orders;

SELECT count(*) FROM orders WHERE created_at::date = '2025-10-01' \g /dev/null
\echo '--- 列を date に変換する'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders WHERE created_at::date = '2025-10-01';

SELECT count(*) FROM orders
WHERE created_at >= '2025-10-01' AND created_at < '2025-10-02' \g /dev/null
\echo '--- 列はそのまま、範囲で書く'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders
WHERE created_at >= '2025-10-01' AND created_at < '2025-10-02';

\echo '--- 順次読みを禁止すると、どうなるか（確認用）'
SET enable_seqscan = off;
SELECT count(*) FROM orders WHERE created_at::date = '2025-10-01' \g /dev/null
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders WHERE created_at::date = '2025-10-01';
RESET enable_seqscan;
