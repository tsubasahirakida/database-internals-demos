-- 10万行を足す
SELECT setseed(0.42);

INSERT INTO products (name, category, price, stock)
SELECT
  '商品' || i,
  (ARRAY['kitchen', 'stationery', 'interior'])[1 + (i % 3)],
  100 + (random() * 9900)::integer,
  (random() * 100)::integer
FROM generate_series(1, 100000) AS i;

SELECT
  count(*) AS rows,
  pg_relation_size('products') AS bytes,
  pg_relation_size('products') / 8192 AS pages,
  round(count(*) / (pg_relation_size('products') / 8192.0), 1) AS rows_per_page
FROM products;
