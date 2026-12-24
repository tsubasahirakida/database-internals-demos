-- 条件（全体の1%）と近傍検索を組み合わせる
\echo '--- 条件つき（そのまま）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id FROM items WHERE category = 7 ORDER BY embedding <=> (SELECT embedding FROM queries WHERE id = 1) LIMIT 10;

SHOW hnsw.iterative_scan;

-- 確かめるための設定。HNSW を使わせる
SET enable_seqscan = off;

\echo '--- HNSW を使わせる'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id FROM items WHERE category = 7 ORDER BY embedding <=> (SELECT embedding FROM queries WHERE id = 1) LIMIT 10;

SET hnsw.iterative_scan = off;

\echo '--- HNSW を使わせて、iterative_scan を off'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id FROM items WHERE category = 7 ORDER BY embedding <=> (SELECT embedding FROM queries WHERE id = 1) LIMIT 10;
