CREATE EXTENSION IF NOT EXISTS pageinspect;

-- ページ 0 のヘッダ
SELECT lower, upper, special, pagesize
FROM page_header(get_raw_page('products', 0));

-- ページ 0 の行ポインタとタプル
SELECT lp, lp_off, lp_len, t_ctid, t_xmin, t_xmax
FROM heap_page_items(get_raw_page('products', 0));
