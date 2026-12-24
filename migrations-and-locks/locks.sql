-- orders のロックを持っている、または待っているセッション
SELECT
  a.application_name AS session,
  l.mode,
  l.granted,
  (SELECT string_agg(b.application_name, ',')
     FROM pg_stat_activity AS b
    WHERE b.pid = ANY (pg_blocking_pids(a.pid))) AS waits_for,
  a.state
FROM pg_locks AS l
JOIN pg_stat_activity AS a USING (pid)
WHERE l.relation = 'orders'::regclass AND a.pid <> pg_backend_pid()
ORDER BY 1;
