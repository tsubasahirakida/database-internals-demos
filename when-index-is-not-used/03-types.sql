-- id は bigint。比べる値の型を変えて、主キーが使われるかを見る
SELECT * FROM orders WHERE id = 500000 \g /dev/null

\echo '--- 文字列のリテラル'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE id = '500000';

\echo '--- numeric の値'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE id = 500000.0;

\echo '--- 型を指定しないパラメータ（プリペアド文）'
PREPARE by_id AS SELECT * FROM orders WHERE id = $1;
EXPLAIN (COSTS OFF) EXECUTE by_id('500000');

\echo '--- numeric を指定したパラメータ'
PREPARE by_id_numeric (numeric) AS SELECT * FROM orders WHERE id = $1;
EXPLAIN (COSTS OFF) EXECUTE by_id_numeric(500000);
