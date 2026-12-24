DROP TABLE IF EXISTS products, order_log;

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  category text NOT NULL,
  price integer NOT NULL CHECK (price >= 0),
  stock integer NOT NULL CHECK (stock >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

SELECT setseed(0.42);

INSERT INTO products (name, category, price, stock)
SELECT
  '商品' || i,
  (ARRAY['kitchen', 'stationery', 'interior'])[1 + (i % 3)],
  100 + (random() * 9900)::integer,
  100
FROM generate_series(1, 100000) AS i;

-- 書き込みの計測に使うテーブル
CREATE TABLE order_log (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  note text NOT NULL
);

-- 行の目印（hint bit）を先に書き終えておく
VACUUM ANALYZE products;
