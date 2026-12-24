-- reads は読み出しの操作の回数、read_bytes は読んだバイト数（PostgreSQL 18 以降）
SELECT context, reads, read_bytes, hits
FROM pg_stat_io
WHERE object = 'relation'
  AND backend_type = 'client backend'
  AND context IN ('normal', 'bulkread')
ORDER BY context;
