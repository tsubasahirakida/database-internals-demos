-- 合計の実行時間が大きい順
SELECT
  round(total_exec_time)::integer AS total_ms,
  calls,
  round(mean_exec_time::numeric, 2) AS mean_ms,
  rows,
  shared_blks_hit AS hit,
  shared_blks_read AS read,
  left(regexp_replace(query, '\s+', ' ', 'g'), 45) AS query
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
ORDER BY total_exec_time DESC
LIMIT 5;

-- 呼ばれた回数が多い順
SELECT calls, round(total_exec_time)::integer AS total_ms,
       left(regexp_replace(query, '\s+', ' ', 'g'), 45) AS query
FROM pg_stat_statements
WHERE dbid = (SELECT oid FROM pg_database WHERE datname = current_database())
ORDER BY calls DESC
LIMIT 3;
