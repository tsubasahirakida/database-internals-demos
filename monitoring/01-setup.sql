DROP TABLE IF EXISTS order_items, orders, users;

SELECT setseed(0.42);

CREATE TABLE users (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email text NOT NULL UNIQUE,
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO users (email, name)
SELECT 'user' || n || '@example.com', 'user ' || n
FROM generate_series(1, 10000) AS n;

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL REFERENCES users (id),
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- orders の中身は第6章と同じ作り方
INSERT INTO orders (user_id, status, created_at)
SELECT
  1 + (random() * 9999)::integer,
  CASE
    WHEN r < 0.6 THEN 'paid'
    WHEN r < 0.9 THEN 'shipped'
    WHEN r < 0.97 THEN 'pending'
    ELSE 'cancelled'
  END,
  timestamptz '2025-01-01 00:00+09' + n * interval '30 seconds'
FROM (SELECT n, random() AS r FROM generate_series(1, 1000000) AS n) AS s;

-- 明細。1注文に2行
CREATE TABLE order_items (
  order_id bigint NOT NULL REFERENCES orders (id),
  product_id bigint NOT NULL,
  quantity integer NOT NULL,
  unit_price integer NOT NULL,
  PRIMARY KEY (order_id, product_id)
);

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
SELECT o, p, 1, 1000
FROM generate_series(1, 1000000) AS o, generate_series(1, 2) AS p;

CREATE INDEX orders_user_id_idx ON orders (user_id);

VACUUM ANALYZE users, orders, order_items;

CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- アプリが使うロール。スーパーユーザーではない（パスワードはデモ用）
DROP ROLE IF EXISTS app_web;
CREATE ROLE app_web LOGIN PASSWORD 'app_web';
GRANT SELECT, INSERT, UPDATE, DELETE ON users, orders, order_items TO app_web;
