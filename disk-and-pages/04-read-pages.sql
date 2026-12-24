-- 1行を取り出すのに、何ページ読むか
-- ctid で場所が分かっていれば、そのページだけを読む
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF, SUMMARY OFF)
SELECT * FROM products WHERE ctid = '(500,1)';

-- 名前にはインデックスがないので、全部のページを順に読む
SET max_parallel_workers_per_gather = 0;

EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF, SUMMARY OFF)
SELECT * FROM products WHERE name = '商品500';

SHOW seq_page_cost;
SHOW random_page_cost;
