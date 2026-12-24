DROP TABLE IF EXISTS order_items, orders, products, users;

CREATE TABLE users (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email text NOT NULL,
  name text NOT NULL,
  nickname text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  category text NOT NULL,
  price integer NOT NULL,
  stock integer NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL REFERENCES users (id),
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE order_items (
  order_id bigint NOT NULL REFERENCES orders (id),
  product_id bigint NOT NULL REFERENCES products (id),
  quantity integer NOT NULL,
  unit_price integer NOT NULL,
  PRIMARY KEY (order_id, product_id)
);

INSERT INTO users (email, name, nickname) VALUES
  ('  Sato@Example.com ', '佐藤', 'さとう'),
  ('suzuki@example.com', '鈴木', NULL),
  ('tanaka@example.com', '田中', '');

INSERT INTO products (name, category, price, stock) VALUES
  ('ノート', '文具', 200, 50),
  ('ボールペン', '文具', 120, 0),
  ('マグカップ', '雑貨', 1200, 10);

-- 日本時間の日付の境目をまたぐように置く
INSERT INTO orders (user_id, status, created_at) VALUES
  (1, 'paid',      '2026-12-01 08:30+09'),
  (2, 'paid',      '2026-12-01 10:00+09'),
  (1, 'cancelled', '2026-12-01 23:30+09'),
  (2, 'paid',      '2026-12-02 00:30+09'),
  (1, 'shipped',   '2026-12-02 12:00+09'),
  (2, 'pending',   '2026-12-03 07:00+09');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
  (1, 1, 2, 200),
  (1, 3, 1, 1200),
  (2, 2, 3, 120),
  (3, 1, 1, 200),
  (4, 3, 2, 1200),
  (5, 1, 5, 200),
  (5, 2, 1, 120);
