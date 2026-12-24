-- 空読み（作った直後の1回目は、管理情報を読む分が混ざる）
SELECT count(*) FROM orders WHERE status = 'paid' AND user_id = 42 \g /dev/null

\echo '--- サブクエリ'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM (SELECT * FROM orders WHERE status = 'paid') AS paid
WHERE user_id = 42;

\echo '--- CTE'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
WITH paid AS (SELECT * FROM orders WHERE status = 'paid')
SELECT * FROM paid WHERE user_id = 42;

\echo '--- MATERIALIZED を付けた CTE'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
WITH paid AS MATERIALIZED (SELECT * FROM orders WHERE status = 'paid')
SELECT * FROM paid WHERE user_id = 42;

\echo '--- 同じ CTE を2回参照する'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
WITH paid AS (SELECT * FROM orders WHERE status = 'paid')
SELECT count(*) FROM paid WHERE user_id = 42
UNION ALL
SELECT count(*) FROM paid WHERE user_id = 43;

\echo '--- 2回参照して、NOT MATERIALIZED を付ける'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
WITH paid AS NOT MATERIALIZED (SELECT * FROM orders WHERE status = 'paid')
SELECT count(*) FROM paid WHERE user_id = 42
UNION ALL
SELECT count(*) FROM paid WHERE user_id = 43;
