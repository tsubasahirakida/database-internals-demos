CREATE EXTENSION IF NOT EXISTS pageinspect;

-- キーは16進のバイト列（下の桁が先）で出るので、整数に戻す関数を作る
CREATE FUNCTION pg_temp.key_of(data text) RETURNS bigint LANGUAGE sql AS $$
  SELECT sum(get_byte(decode(replace(data, ' ', ''), 'hex'), i) * 256::numeric ^ i)::bigint
  FROM generate_series(0, 7) AS i
$$;

\echo '--- メタページ：根のページ番号と高さ'
SELECT root, level FROM bt_metap('orders_pkey') \gset
\echo root = :root, level = :level

\echo '--- 根のページの中身'
SELECT itemoffset, ctid, pg_temp.key_of(NULLIF(data, '')) AS min_key
FROM bt_page_items('orders_pkey', :root);

\echo '--- id = 500000 を根から順にたどる'
-- 根：500000 以下で最大のキーを持つ案内を選ぶ（ctid の1つ目が下のページ番号）
SELECT split_part(btrim(ctid::text, '()'), ',', 1) AS mid
FROM bt_page_items('orders_pkey', :root)
WHERE data = '' OR pg_temp.key_of(data) <= 500000
ORDER BY itemoffset DESC LIMIT 1 \gset

SELECT split_part(btrim(ctid::text, '()'), ',', 1) AS leaf
FROM bt_page_items('orders_pkey', :mid)
WHERE data = '' OR pg_temp.key_of(data) <= 500000
ORDER BY itemoffset DESC LIMIT 1 \gset

\echo 中間ページ = :mid, 葉ページ = :leaf

SELECT blkno, type, live_items, btpo_level, btpo_prev, btpo_next
FROM bt_multi_page_stats('orders_pkey', :leaf, 1);

SELECT itemoffset, ctid AS table_ctid, pg_temp.key_of(data) AS key
FROM bt_page_items('orders_pkey', :leaf)
WHERE pg_temp.key_of(data) BETWEEN 499999 AND 500001;
