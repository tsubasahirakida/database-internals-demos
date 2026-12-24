-- 注文のない利用者を1人足す（削除を試すため）
INSERT INTO users (email, name) VALUES ('no-order@example.com', 'no order');
ANALYZE users;

\echo '--- users と orders の外部キーの列に、インデックスはあるか'
SELECT indexname FROM pg_indexes WHERE tablename = 'orders' ORDER BY indexname;

DROP INDEX orders_user_id_idx;

SELECT count(*) FROM users AS u JOIN orders AS o ON o.user_id = u.id WHERE u.id <= 5 \g /dev/null
\echo '--- インデックスを消して、利用者5人の注文'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT u.name, o.id, o.status
FROM users AS u
JOIN orders AS o ON o.user_id = u.id
WHERE u.id <= 5;

\echo '--- 注文のない利用者を削除（インデックスなし）'
BEGIN;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF)
DELETE FROM users WHERE email = 'no-order@example.com';
ROLLBACK;

CREATE INDEX orders_user_id_idx ON orders (user_id);
ANALYZE orders;

\echo '--- 同じ削除（インデックスあり）'
BEGIN;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, BUFFERS OFF)
DELETE FROM users WHERE email = 'no-order@example.com';
ROLLBACK;
