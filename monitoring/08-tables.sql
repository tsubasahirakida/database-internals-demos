-- テーブルごとの古い行と、順次読み
SELECT relname, n_live_tup, n_dead_tup,
       last_autovacuum::timestamp(0) AS last_autovacuum,
       seq_scan, seq_tup_read, idx_scan
FROM pg_stat_user_tables
ORDER BY seq_tup_read DESC;

-- 一度も使われていないインデックス
SELECT relname AS table_name, indexrelname AS index_name, idx_scan,
       pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_stat_user_indexes
WHERE idx_scan = 0
ORDER BY pg_relation_size(indexrelid) DESC;

-- XID の周回までの目安（第12章）と、デッドロック、一時ファイル
SELECT datname, age(datfrozenxid) AS xid_age,
       current_setting('autovacuum_freeze_max_age') AS freeze_max_age
FROM pg_database WHERE datname = current_database();

SELECT deadlocks, temp_files, pg_size_pretty(temp_bytes) AS temp_bytes
FROM pg_stat_database WHERE datname = current_database();
