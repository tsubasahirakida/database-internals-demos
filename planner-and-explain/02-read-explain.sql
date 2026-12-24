-- 空読み
SELECT status, count(*) FROM orders WHERE user_id <= 100
GROUP BY status ORDER BY count(*) DESC \g /dev/null

\echo '--- EXPLAIN（実行しない。見積もりだけ）'
EXPLAIN
SELECT status, count(*) FROM orders WHERE user_id <= 100
GROUP BY status ORDER BY count(*) DESC;

\echo '--- EXPLAIN ANALYZE（実行する）'
EXPLAIN ANALYZE
SELECT status, count(*) FROM orders WHERE user_id <= 100
GROUP BY status ORDER BY count(*) DESC;
