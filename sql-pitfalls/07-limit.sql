-- 価格が3種類しかない200行。同じ価格の行が60行以上ある
DROP TABLE IF EXISTS items;
CREATE TABLE items (id integer PRIMARY KEY, price integer NOT NULL);
INSERT INTO items SELECT n, 100 * (1 + n % 3) FROM generate_series(1, 200) AS n;
ANALYZE items;

\echo '--- 価格順の1ページ目（5件ずつ）'
SELECT id, price FROM items ORDER BY price LIMIT 5 OFFSET 0;

\echo '--- 2ページ目'
SELECT id, price FROM items ORDER BY price LIMIT 5 OFFSET 5;

\echo '--- id まで指定した1ページ目と2ページ目'
SELECT id, price FROM items ORDER BY price, id LIMIT 5 OFFSET 0;
SELECT id, price FROM items ORDER BY price, id LIMIT 5 OFFSET 5;
