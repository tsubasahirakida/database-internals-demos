SELECT
  relname,
  pg_relation_size(oid) / 8192 AS pages,
  pg_size_pretty(pg_relation_size(oid)) AS size
FROM pg_class
WHERE relname IN ('orders', 'orders_pkey', 'orders_user_id_idx')
ORDER BY relname;

-- user_id のインデックスは、同じキーをまとめて持つ（tids は行の場所の一覧）
SELECT itemoffset, itemlen, array_length(tids, 1) AS rows
FROM bt_page_items('orders_user_id_idx', 1)
LIMIT 4;

-- 範囲：葉を左から右へ読む
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE id BETWEEN 500000 AND 500999;

-- 並び順：葉を右端から逆にたどるので、並べ替えが要らない
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders ORDER BY id DESC LIMIT 5;
