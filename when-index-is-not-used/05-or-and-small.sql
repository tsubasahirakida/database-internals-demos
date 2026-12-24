SET timezone = 'Asia/Tokyo';

CREATE INDEX orders_user_id_idx ON orders (user_id);
ANALYZE orders;

SELECT * FROM orders WHERE user_id = 42 OR id = 500000 \g /dev/null
\echo '--- OR の両側にインデックスがある'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 OR id = 500000;

SELECT * FROM orders WHERE user_id = 42 OR status = 'cancelled' \g /dev/null
\echo '--- OR の片側にインデックスがない'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42 OR status = 'cancelled';

DROP INDEX orders_user_id_idx;

-- 小さいテーブル：インデックスがあっても、順次読みが選ばれる
CREATE TABLE tiny (id integer PRIMARY KEY, label text NOT NULL);
INSERT INTO tiny SELECT n, 'item ' || n FROM generate_series(1, 100) AS n;
ANALYZE tiny;

\echo '--- 100行のテーブル'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM tiny WHERE id = 42;

\echo '--- 順次読みを禁止（確認用）'
SET enable_seqscan = off;
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM tiny WHERE id = 42;
RESET enable_seqscan;

DROP TABLE tiny;
