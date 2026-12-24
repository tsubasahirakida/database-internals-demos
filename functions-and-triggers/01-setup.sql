DROP TABLE IF EXISTS orders, products, product_history, tax_rates;

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  price integer NOT NULL CHECK (price >= 0),
  stock integer NOT NULL CHECK (stock >= 0),
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO products (name, price, stock, updated_at) VALUES
  ('ノート', 200, 50, '2026-01-01 00:00+09'),
  ('ボールペン', 120, 100, '2026-01-01 00:00+09'),
  ('マグカップ', 1200, 10, '2026-01-01 00:00+09');

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  status text NOT NULL,
  created_at timestamptz NOT NULL
);

-- 2025年の1年に、5分おきで10万件
INSERT INTO orders (status, created_at)
SELECT 'pending', timestamptz '2025-01-01 00:00+09' + n * interval '5 minutes'
FROM generate_series(1, 100000) AS n;

VACUUM ANALYZE products, orders;
