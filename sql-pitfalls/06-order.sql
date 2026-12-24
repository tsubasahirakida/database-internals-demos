\pset null 'NULL'

\echo '--- ORDER BY なし'
SELECT ctid, id, name, stock FROM products;

UPDATE products SET stock = stock - 1 WHERE id = 1;

\echo '--- 1行を UPDATE した後の、同じ SELECT'
SELECT ctid, id, name, stock FROM products;

\echo '--- DESC は NULL が先頭に来る'
SELECT name, referrer_id FROM users ORDER BY referrer_id DESC, id;

\echo '--- NULLS LAST を付ける'
SELECT name, referrer_id FROM users ORDER BY referrer_id DESC NULLS LAST, id;
