DROP TABLE IF EXISTS products;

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

-- ctid は (ページ番号, ページの中の番号)
SELECT ctid, id, name, price FROM products;

SELECT pg_relation_filepath('products'), pg_relation_size('products');
