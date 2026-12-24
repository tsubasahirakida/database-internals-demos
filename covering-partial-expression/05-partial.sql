SET timezone = 'Asia/Tokyo';

-- 未処理（pending）の注文だけのインデックス
CREATE INDEX orders_pending_idx ON orders (created_at) WHERE status = 'pending';
-- 比べるための、全行のインデックス
CREATE INDEX orders_status_created_idx ON orders (status, created_at);

\echo '--- 大きさ（ページ数）'
SELECT relname, relpages FROM pg_class
WHERE relname IN ('orders_pending_idx', 'orders_status_created_idx')
ORDER BY relname;

DROP INDEX orders_status_created_idx;
ANALYZE orders;

SELECT id, created_at FROM orders
WHERE status = 'pending' ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- status = pending'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id, created_at FROM orders
WHERE status = 'pending' ORDER BY created_at DESC LIMIT 20;

SELECT id, created_at FROM orders
WHERE status = 'paid' ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- status = paid（インデックスの条件に合わない）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id, created_at FROM orders
WHERE status = 'paid' ORDER BY created_at DESC LIMIT 20;

-- status を後から渡すプリペアド文
PREPARE recent (text) AS
SELECT id, created_at FROM orders
WHERE status = $1 ORDER BY created_at DESC LIMIT 20;

\echo '--- 値を見て計画を作る（custom plan）'
SET plan_cache_mode = force_custom_plan;
EXPLAIN (COSTS OFF) EXECUTE recent('pending');

\echo '--- 値を見ないで作る計画（generic plan）'
SET plan_cache_mode = force_generic_plan;
EXPLAIN (COSTS OFF) EXECUTE recent('pending');

\echo '--- 既定（auto）で6回目'
RESET plan_cache_mode;
DEALLOCATE recent;
PREPARE recent (text) AS
SELECT id, created_at FROM orders
WHERE status = $1 ORDER BY created_at DESC LIMIT 20;
EXECUTE recent('pending') \g /dev/null
EXECUTE recent('pending') \g /dev/null
EXECUTE recent('pending') \g /dev/null
EXECUTE recent('pending') \g /dev/null
EXECUTE recent('pending') \g /dev/null
EXPLAIN (COSTS OFF) EXECUTE recent('pending');

DROP INDEX orders_pending_idx;
