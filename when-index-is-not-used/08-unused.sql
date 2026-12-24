-- 統計を0に戻してから、よく使うクエリと使わないインデックスを用意する
CREATE INDEX orders_user_id_idx ON orders (user_id);
CREATE INDEX orders_status_created_idx ON orders (status, created_at);
ANALYZE orders;
SELECT pg_stat_reset();

SELECT count(*) FROM orders WHERE user_id = 42 \g /dev/null
SELECT count(*) FROM orders WHERE user_id = 43 \g /dev/null
SELECT * FROM orders WHERE id = 1 \g /dev/null

SELECT pg_stat_force_next_flush();

SELECT
  s.relname AS table_name,
  s.indexrelname AS index_name,
  s.idx_scan,
  s.last_idx_scan IS NOT NULL AS used,
  i.indisunique AS is_unique,
  pg_size_pretty(pg_relation_size(s.indexrelid)) AS size
FROM pg_stat_user_indexes AS s
JOIN pg_index AS i ON i.indexrelid = s.indexrelid
WHERE s.relname = 'orders'
ORDER BY s.idx_scan, s.indexrelname;

DROP INDEX orders_user_id_idx, orders_status_created_idx;
