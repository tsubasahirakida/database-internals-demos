-- 空読み
SELECT count(*) FROM orders \g /dev/null
SELECT count(user_id) FROM orders WHERE user_id > 0 \g /dev/null

\echo '--- 全利用者（10,000人）：DISTINCT ON'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT DISTINCT ON (user_id) user_id, id, created_at
FROM orders
ORDER BY user_id, created_at DESC;

\echo '--- 全利用者：LATERAL'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT u.id, o.id, o.created_at
FROM users AS u
CROSS JOIN LATERAL (
  SELECT id, created_at FROM orders
  WHERE user_id = u.id
  ORDER BY created_at DESC
  LIMIT 1
) AS o;

\echo '--- 20人だけ：DISTINCT ON'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT DISTINCT ON (user_id) user_id, id, created_at
FROM orders
WHERE user_id <= 20
ORDER BY user_id, created_at DESC;

\echo '--- 20人だけ：LATERAL'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT u.id, o.id, o.created_at
FROM users AS u
CROSS JOIN LATERAL (
  SELECT id, created_at FROM orders
  WHERE user_id = u.id
  ORDER BY created_at DESC
  LIMIT 1
) AS o
WHERE u.id <= 20;
