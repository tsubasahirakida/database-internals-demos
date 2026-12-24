-- 厳密な検索と、HNSW の近似検索を比べる
DROP INDEX IF EXISTS items_embedding_idx;

-- 空読み
SELECT id FROM items ORDER BY embedding <=> (SELECT embedding FROM queries WHERE id = 1) LIMIT 10 \g /dev/null

\echo '--- インデックスなし（厳密）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id FROM items ORDER BY embedding <=> (SELECT embedding FROM queries WHERE id = 1) LIMIT 10;

-- 20本の検索の正解（上位10件）を控える
DROP TABLE IF EXISTS exact_top10;
CREATE TABLE exact_top10 AS
SELECT q.id AS query_id, t.id AS item_id
FROM queries AS q
CROSS JOIN LATERAL (
  SELECT id FROM items ORDER BY embedding <=> q.embedding LIMIT 10
) AS t;

CREATE INDEX items_embedding_idx ON items USING hnsw (embedding vector_cosine_ops);

SELECT id FROM items ORDER BY embedding <=> (SELECT embedding FROM queries WHERE id = 1) LIMIT 10 \g /dev/null

\echo '--- HNSW（近似）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT id FROM items ORDER BY embedding <=> (SELECT embedding FROM queries WHERE id = 1) LIMIT 10;

SELECT pg_size_pretty(pg_relation_size('items')) AS table_size,
       pg_size_pretty(pg_relation_size('items_embedding_idx')) AS hnsw_size;
