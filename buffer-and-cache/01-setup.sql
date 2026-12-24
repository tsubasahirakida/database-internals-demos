DROP TABLE IF EXISTS products, orders;
CREATE EXTENSION IF NOT EXISTS pg_buffercache;

SELECT setseed(0.42);

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  category text NOT NULL,
  price integer NOT NULL CHECK (price >= 0),
  stock integer NOT NULL CHECK (stock >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO products (name, category, price, stock)
SELECT
  '商品' || i,
  (ARRAY['kitchen', 'stationery', 'interior'])[1 + (i % 3)],
  100 + (random() * 9900)::integer,
  (random() * 100)::integer
FROM generate_series(1, 100000) AS i;

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO orders (user_id, status)
SELECT
  1 + (random() * 9999)::integer,
  CASE
    WHEN r < 0.6 THEN 'paid'
    WHEN r < 0.9 THEN 'shipped'
    WHEN r < 0.97 THEN 'pending'
    ELSE 'cancelled'
  END
FROM (SELECT random() AS r FROM generate_series(1, 1000000)) AS s;

VACUUM ANALYZE;
CHECKPOINT;

SELECT
  relname,
  pg_relation_size(oid) / 8192 AS pages
FROM pg_class
WHERE relname IN ('products', 'orders')
ORDER BY relname;

SHOW shared_buffers;
