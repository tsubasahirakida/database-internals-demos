-- 上位10件のうち、正解が何件入るか（20本の平均）
CREATE OR REPLACE FUNCTION pg_temp.recall()
RETURNS TABLE (first_query bigint, average numeric, worst bigint)
LANGUAGE sql AS $$
  WITH per_query AS (
    SELECT q.id, count(e.item_id) AS hits
    FROM queries AS q
    CROSS JOIN LATERAL (
      SELECT id FROM items ORDER BY embedding <=> q.embedding LIMIT 10
    ) AS t
    LEFT JOIN exact_top10 AS e ON e.query_id = q.id AND e.item_id = t.id
    GROUP BY q.id
  )
  SELECT max(hits) FILTER (WHERE id = 1), round(avg(hits), 2), min(hits)
  FROM per_query
$$;

-- LATERAL の中の検索にも、インデックスを使わせる
SET enable_seqscan = off;

SET hnsw.ef_search = 40;
SELECT 40 AS ef_search, * FROM pg_temp.recall();
SET hnsw.ef_search = 200;
SELECT 200 AS ef_search, * FROM pg_temp.recall();
SET hnsw.ef_search = 400;
SELECT 400 AS ef_search, * FROM pg_temp.recall();
