DROP TABLE IF EXISTS counters, products;

CREATE TABLE counters (
  id integer PRIMARY KEY,
  n integer NOT NULL
);

INSERT INTO counters (id, n) VALUES (1, 0);

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  category text NOT NULL,
  price integer NOT NULL CHECK (price >= 0),
  stock integer NOT NULL CHECK (stock >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO products (name, category, price, stock) VALUES
  ('マグカップ', 'kitchen', 1200, 30),
  ('ノート', 'stationery', 300, 100),
  ('デスクライト', 'interior', 4800, 5);
