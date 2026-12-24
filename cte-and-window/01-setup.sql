DROP TABLE IF EXISTS orders, users, products, order_items, sales, categories;

-- orders は第6章と同じ 100万行
SELECT setseed(0.42);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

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

CREATE INDEX orders_user_id_created_at_idx ON orders (user_id, created_at DESC);

CREATE TABLE users (
  id bigint PRIMARY KEY,
  name text NOT NULL
);
INSERT INTO users SELECT n, 'user' || n FROM generate_series(1, 10000) AS n;

-- ここから下は、結果を目で追える小さなテーブル
CREATE TABLE products (
  id bigint PRIMARY KEY,
  name text NOT NULL,
  category text NOT NULL
);
INSERT INTO products VALUES
  (1, 'マグカップ', 'kitchen'),
  (2, '皿', 'kitchen'),
  (3, 'スプーン', 'kitchen'),
  (4, 'まな板', 'kitchen'),
  (5, 'ノート', 'stationery'),
  (6, 'ボールペン', 'stationery'),
  (7, '消しゴム', 'stationery'),
  (8, '定規', 'stationery');

CREATE TABLE order_items (
  order_id bigint NOT NULL,
  product_id bigint NOT NULL REFERENCES products (id),
  quantity integer NOT NULL,
  unit_price integer NOT NULL,
  PRIMARY KEY (order_id, product_id)
);
INSERT INTO order_items VALUES
  (1, 1, 5, 1200), (2, 2, 4, 900), (3, 3, 12, 300), (4, 4, 1, 2500),
  (5, 5, 10, 300), (6, 6, 20, 150), (7, 7, 30, 100), (8, 8, 5, 200);

-- 日ごとの売上。12月2日は2件、12月3日は0件
CREATE TABLE sales (
  id bigint PRIMARY KEY,
  sold_on date NOT NULL,
  amount integer NOT NULL
);
INSERT INTO sales VALUES
  (1, '2026-12-01', 1000),
  (2, '2026-12-02', 500),
  (3, '2026-12-02', 700),
  (4, '2026-12-04', 300),
  (5, '2026-12-05', 900);

-- カテゴリーの親子
CREATE TABLE categories (
  id bigint PRIMARY KEY,
  name text NOT NULL,
  parent_id bigint REFERENCES categories (id)
);
INSERT INTO categories VALUES
  (1, '全商品', NULL),
  (2, '文房具', 1),
  (3, 'ノート', 2),
  (4, '筆記具', 2),
  (5, 'ボールペン', 4),
  (6, 'キッチン', 1);

VACUUM ANALYZE;
