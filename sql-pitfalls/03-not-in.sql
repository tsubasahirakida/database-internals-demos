\pset null 'NULL'

\echo '--- 誰も紹介していない人：NOT IN'
SELECT name FROM users
WHERE id NOT IN (SELECT referrer_id FROM users)
ORDER BY id;

\echo '--- NOT IN の中身'
SELECT 1 NOT IN (2, NULL) AS "1 NOT IN (2, NULL)",
       1 IN (1, NULL) AS "1 IN (1, NULL)",
       3 <> ALL (ARRAY[1, NULL]) AS "3 <> ALL (ARRAY[1, NULL])";

\echo '--- 誰も紹介していない人：NOT EXISTS'
SELECT u.name FROM users AS u
WHERE NOT EXISTS (
  SELECT 1 FROM users AS r WHERE r.referrer_id = u.id
)
ORDER BY u.id;

\echo '--- 実行計画：NULL になりうる列に NOT IN'
EXPLAIN (COSTS OFF)
SELECT name FROM users
WHERE id NOT IN (SELECT referrer_id FROM users);

\echo '--- 実行計画：NOT NULL の列に NOT IN（注文のない人）'
EXPLAIN (COSTS OFF)
SELECT name FROM users
WHERE id NOT IN (SELECT user_id FROM orders);

\echo '--- 実行計画：NOT EXISTS'
EXPLAIN (COSTS OFF)
SELECT u.name FROM users AS u
WHERE NOT EXISTS (
  SELECT 1 FROM users AS r WHERE r.referrer_id = u.id
);
