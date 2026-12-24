SELECT datcollate FROM pg_database WHERE datname = current_database();

CREATE INDEX users_email_idx ON users (email);
ANALYZE users;

SELECT * FROM users WHERE email LIKE 'user4242%' \g /dev/null
\echo '--- 前方一致（ふつうのインデックス）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM users WHERE email LIKE 'user4242%';

CREATE INDEX users_email_pattern_idx ON users (email text_pattern_ops);
ANALYZE users;

SELECT * FROM users WHERE email LIKE 'user4242%' \g /dev/null
\echo '--- 前方一致（text_pattern_ops）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM users WHERE email LIKE 'user4242%';

SELECT * FROM users WHERE email LIKE '%4242@example.com' \g /dev/null
\echo '--- 後方一致'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM users WHERE email LIKE '%4242@example.com';

DROP INDEX users_email_idx, users_email_pattern_idx;
