-- 共有バッファに、どのテーブルが何ページ載っているか
SELECT
  c.relname,
  count(*) AS buffered_pages,
  pg_relation_size(c.oid) / 8192 AS total_pages
FROM pg_buffercache AS b
JOIN pg_class AS c ON b.relfilenode = pg_relation_filenode(c.oid)
WHERE b.reldatabase = (SELECT oid FROM pg_database WHERE datname = current_database())
  AND b.relforknumber = 0  -- 本体のページだけ数える（空き領域の管理などのファイルは除く）
  AND c.relname IN ('products', 'orders')
GROUP BY c.relname, c.oid
ORDER BY c.relname;
