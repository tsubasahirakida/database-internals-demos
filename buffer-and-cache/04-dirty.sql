CHECKPOINT;

\echo '--- UPDATE の前'
SELECT count(*) AS dirty_pages FROM pg_buffercache WHERE isdirty;

UPDATE products SET stock = stock + 1 WHERE id <= 1000;

\echo '--- UPDATE の後'
SELECT count(*) AS dirty_pages FROM pg_buffercache WHERE isdirty;

CHECKPOINT;

\echo '--- CHECKPOINT の後'
SELECT count(*) AS dirty_pages FROM pg_buffercache WHERE isdirty;
