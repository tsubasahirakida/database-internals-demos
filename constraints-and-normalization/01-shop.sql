-- 制約を付けた、小さなショップの4テーブル
DROP TABLE IF EXISTS order_items, orders, products, users;

CREATE TABLE users (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email text NOT NULL UNIQUE,
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  price integer NOT NULL CHECK (price >= 0),
  stock integer NOT NULL CHECK (stock >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL REFERENCES users,
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'paid', 'shipped', 'cancelled')),
  paid_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT orders_paid_at_matches_status
    CHECK ((status IN ('paid', 'shipped')) = (paid_at IS NOT NULL))
);
CREATE INDEX orders_user_id_idx ON orders (user_id);

CREATE TABLE order_items (
  order_id bigint NOT NULL REFERENCES orders ON DELETE CASCADE,
  product_id bigint NOT NULL REFERENCES products,
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_price integer NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (order_id, product_id)
);
CREATE INDEX order_items_product_id_idx ON order_items (product_id);

INSERT INTO users (email, name) VALUES ('alice@example.com', 'Alice');
INSERT INTO products (name, price, stock) VALUES ('りんご', 100, 10), ('ぶどう', 500, 3);
INSERT INTO orders (user_id) VALUES (1);
INSERT INTO order_items VALUES (1, 1, 2, 100);

\echo '--- 値の範囲'
INSERT INTO products (name, price, stock) VALUES ('みかん', -100, 1);

\echo '--- 状態と日時の組み合わせ'
UPDATE orders SET status = 'paid' WHERE id = 1;

\echo '--- NULL'
INSERT INTO users (email, name) VALUES ('bob@example.com', NULL);

\echo '--- 存在しない利用者の注文'
INSERT INTO orders (user_id) VALUES (999);
