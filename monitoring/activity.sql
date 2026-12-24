-- 開いているトランザクションと、待っているセッション
SELECT
  pid,
  application_name AS app,
  state,
  round(extract(epoch FROM now() - xact_start)) AS xact_sec,
  wait_event_type AS wait_type,
  wait_event,
  pg_blocking_pids(pid) AS blocked_by,
  left(query, 40) AS query
FROM pg_stat_activity
WHERE datname = current_database()
  AND xact_start IS NOT NULL
  AND pid <> pg_backend_pid()
ORDER BY xact_start;
