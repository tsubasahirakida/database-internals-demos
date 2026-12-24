SET timezone = 'Asia/Tokyo';
CREATE EXTENSION IF NOT EXISTS pg_visibility;

-- 実験の途中で自動の VACUUM が走らないようにする（デモ専用の設定）
ALTER TABLE orders SET (autovacuum_enabled = off);

CREATE INDEX orders_user_created_idx ON orders (user_id, created_at);
ANALYZE orders;

SELECT created_at FROM orders WHERE user_id = 42 \g /dev/null
SELECT * FROM orders WHERE user_id = 42 \g /dev/null

\echo '--- 要る列がインデックスにそろっている'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT created_at FROM orders WHERE user_id = 42;

\echo '--- インデックスにない列もいる'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;

\echo '--- visibility map の印が付いたページ'
SELECT all_visible FROM pg_visibility_map_summary('orders');

-- 利用者 42 の注文を50件更新する
UPDATE orders SET status = 'shipped'
WHERE id IN (SELECT id FROM orders WHERE user_id = 42 ORDER BY id LIMIT 50);

\echo '--- 更新した直後'
SELECT all_visible FROM pg_visibility_map_summary('orders');
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT created_at FROM orders WHERE user_id = 42;

\echo '--- もう一度'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT created_at FROM orders WHERE user_id = 42;
SELECT all_visible FROM pg_visibility_map_summary('orders');
