-- 大きさと、インデックスの葉の詰まり具合
SELECT c.relname AS table_name,
       pg_relation_size(c.oid) / 8192 AS table_pages,
       pg_relation_size(i.indexrelid) / 8192 AS index_pages,
       pg_size_pretty(pg_relation_size(i.indexrelid)) AS index_size
FROM pg_class AS c
JOIN pg_index AS i ON i.indrelid = c.oid AND i.indisprimary
WHERE c.relname IN ('orders_int', 'orders_v4', 'orders_v7')
ORDER BY c.relname;

SELECT name, s.leaf_pages, s.avg_leaf_density, s.leaf_fragmentation
FROM (VALUES ('orders_int_pkey'), ('orders_v4_pkey'), ('orders_v7_pkey')) AS v (name),
     LATERAL pgstatindex(v.name) AS s;
