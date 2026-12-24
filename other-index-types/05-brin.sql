SET timezone = 'Asia/Tokyo';

-- 同じ行を、ばらばらの順に入れ直したテーブル
DROP TABLE IF EXISTS orders_shuffled;
CREATE TABLE orders_shuffled (LIKE orders);
SELECT setseed(0.1);
INSERT INTO orders_shuffled SELECT * FROM orders ORDER BY random();

CREATE INDEX orders_created_brin ON orders USING brin (created_at);
CREATE INDEX orders_shuffled_brin ON orders_shuffled USING brin (created_at);
VACUUM ANALYZE orders, orders_shuffled;

\echo '--- 列の値と物理的な順の相関'
SELECT tablename, correlation FROM pg_stats
WHERE attname = 'created_at' AND tablename LIKE 'orders%'
ORDER BY tablename;

SELECT count(*) FROM orders
WHERE created_at >= '2025-10-01' AND created_at < '2025-10-02' \g /dev/null
\echo '--- BRIN：追加した順のテーブル'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders
WHERE created_at >= '2025-10-01' AND created_at < '2025-10-02';

SELECT count(*) FROM orders_shuffled
WHERE created_at >= '2025-10-01' AND created_at < '2025-10-02' \g /dev/null
\echo '--- BRIN：ばらばらに入れたテーブル'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders_shuffled
WHERE created_at >= '2025-10-01' AND created_at < '2025-10-02';

\echo '--- 順次読みを禁止して、BRIN を使わせる（確認用）'
SET enable_seqscan = off;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders_shuffled
WHERE created_at >= '2025-10-01' AND created_at < '2025-10-02';
RESET enable_seqscan;

DROP TABLE orders_shuffled;
DROP INDEX orders_created_brin;
