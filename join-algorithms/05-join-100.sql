-- 06-n-plus-one.ts の JOIN が、DB の中で何をするか
SELECT o.id, u.name FROM orders AS o JOIN users AS u ON u.id = o.user_id
ORDER BY o.id DESC LIMIT 100 \g /dev/null

EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT o.id, u.name
FROM orders AS o
JOIN users AS u ON u.id = o.user_id
ORDER BY o.id DESC
LIMIT 100;
