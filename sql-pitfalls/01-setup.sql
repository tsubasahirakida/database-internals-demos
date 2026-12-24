DROP TABLE IF EXISTS payments, order_items, orders, products, users;

CREATE TABLE users (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email text NOT NULL UNIQUE,
  name text NOT NULL,
  -- 紹介してくれた利用者。紹介なしで登録した人は NULL
  referrer_id bigint REFERENCES users (id),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  category text NOT NULL,
  price integer NOT NULL CHECK (price >= 0),
  stock integer NOT NULL CHECK (stock >= 0),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL REFERENCES users (id),
  status text NOT NULL,
  created_at timestamptz NOT NULL
);

CREATE TABLE order_items (
  order_id bigint NOT NULL REFERENCES orders (id),
  product_id bigint NOT NULL REFERENCES products (id),
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_price integer NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (order_id, product_id)
);

-- 支払い。ポイントとカードの併用があるので、注文1件に複数の行が付く
CREATE TABLE payments (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_id bigint NOT NULL REFERENCES orders (id),
  method text NOT NULL,
  amount integer NOT NULL CHECK (amount > 0)
);

INSERT INTO users (email, name, referrer_id) VALUES
  ('sato@example.com', '佐藤', NULL),
  ('suzuki@example.com', '鈴木', 1),
  ('takahashi@example.com', '高橋', 1),
  ('tanaka@example.com', '田中', 2),
  ('ito@example.com', '伊藤', NULL);

INSERT INTO products (name, category, price, stock) VALUES
  ('マグカップ', 'kitchen', 1200, 30),
  ('ノート', 'stationery', 300, 100),
  ('デスクライト', 'interior', 4800, 5),
  ('ボールペン', 'stationery', 300, 200);

INSERT INTO orders (user_id, status, created_at) VALUES
  (1, 'paid', '2026-12-01 10:00+09'),
  (1, 'paid', '2026-12-02 10:00+09'),
  (2, 'paid', '2026-12-03 10:00+09'),
  (3, 'cancelled', '2026-12-04 10:00+09');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
  (1, 1, 1, 1200),
  (1, 2, 2, 300),
  (2, 3, 1, 4800),
  (3, 2, 1, 300),
  (3, 4, 1, 300),
  (4, 1, 1, 1200);

INSERT INTO payments (order_id, method, amount) VALUES
  (1, 'card', 1500),
  (1, 'point', 300),
  (2, 'card', 4800),
  (3, 'card', 600);
