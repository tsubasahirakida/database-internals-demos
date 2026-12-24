SELECT count(*) FROM users AS u JOIN orders AS o ON o.user_id = u.id WHERE u.id <= 5 \g /dev/null
\echo '--- 利用者5人の注文'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT u.name, o.id, o.status
FROM users AS u
JOIN orders AS o ON o.user_id = u.id
WHERE u.id <= 5;

SELECT count(*) FROM users AS u JOIN orders AS o ON o.user_id = u.id \g /dev/null
\echo '--- 全員の注文（100万行）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT u.name, o.id, o.status
FROM users AS u
JOIN orders AS o ON o.user_id = u.id;

SELECT o.id FROM orders AS o JOIN order_items AS i ON i.order_id = o.id ORDER BY o.id LIMIT 20 \g /dev/null
\echo '--- 注文と明細を、注文の順に20行'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT o.id, o.status, i.product_id, i.quantity
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.id
ORDER BY o.id
LIMIT 20;
