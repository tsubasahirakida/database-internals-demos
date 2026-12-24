SET timezone = 'Asia/Tokyo';

-- 1) user_id だけのインデックス：並べ替えが要る
CREATE INDEX orders_user_id_idx ON orders (user_id);
ANALYZE orders;
SELECT * FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- (user_id)'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

DROP INDEX orders_user_id_idx;

-- 2) (user_id, created_at)：並んだまま取り出せる
CREATE INDEX orders_user_created_idx ON orders (user_id, created_at);
ANALYZE orders;
SELECT * FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- (user_id, created_at)'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

-- 次のページ：前のページの最後の created_at より古い20件
SELECT created_at FROM orders
WHERE user_id = 42 ORDER BY created_at DESC LIMIT 1 OFFSET 19 \gset

SELECT * FROM orders WHERE user_id = 42 AND created_at < :'created_at'
ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- (user_id, created_at) 次のページ'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 AND created_at < :'created_at'
ORDER BY created_at DESC LIMIT 20;

DROP INDEX orders_user_created_idx;

-- 3) (created_at, user_id)：新しい順にたどりながら、user_id を探す
CREATE INDEX orders_created_user_idx ON orders (created_at, user_id);
ANALYZE orders;
SELECT * FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20 \g /dev/null

\echo '--- (created_at, user_id)'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 ORDER BY created_at DESC LIMIT 20;

DROP INDEX orders_created_user_idx;
