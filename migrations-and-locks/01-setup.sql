DROP TABLE IF EXISTS orders, users;

SELECT setseed(0.42);

CREATE TABLE users (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL
);
INSERT INTO users (name) SELECT 'user' || n FROM generate_series(1, 10000) AS n;

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  quantity integer NOT NULL DEFAULT 1,
  memo varchar(20) DEFAULT 'none',
  created_at timestamptz NOT NULL DEFAULT now(),
  -- タイムゾーンなしの列。日本時間の「壁の時計」を入れている（第20章）
  shipped_at timestamp
);

-- 第6章と同じ user_id、status、created_at
INSERT INTO orders (user_id, status, created_at, shipped_at)
SELECT
  1 + (random() * 9999)::integer,
  CASE
    WHEN r < 0.6 THEN 'paid'
    WHEN r < 0.9 THEN 'shipped'
    WHEN r < 0.97 THEN 'pending'
    ELSE 'cancelled'
  END,
  t,
  (t AT TIME ZONE 'Asia/Tokyo') + interval '1 day'
FROM (
  SELECT random() AS r, timestamptz '2025-01-01 00:00+09' + n * interval '30 seconds' AS t
  FROM generate_series(1, 1000000) AS n
) AS s;

VACUUM ANALYZE users, orders;

SELECT count(*) AS orders, pg_size_pretty(pg_relation_size('orders')) AS size FROM orders;
