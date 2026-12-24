-- ctid は行の場所、xmin は作ったトランザクション、xmax は消した（更新した）トランザクション
SELECT ctid, xmin, xmax, * FROM products ORDER BY id;

UPDATE products SET stock = 29 WHERE name = 'マグカップ';
DELETE FROM products WHERE name = 'ノート';

SELECT ctid, xmin, xmax, * FROM products ORDER BY id;

-- ページの中には、見えなくなった行も残っている
SELECT lp, lp_flags, t_xmin, t_xmax, t_ctid
FROM heap_page_items(get_raw_page('products', 0));
