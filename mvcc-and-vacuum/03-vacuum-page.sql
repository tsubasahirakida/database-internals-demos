VACUUM products;

SELECT lp, lp_flags, t_xmin, t_xmax, t_ctid
FROM heap_page_items(get_raw_page('products', 0));

SELECT ctid, xmin, xmax, * FROM products;
