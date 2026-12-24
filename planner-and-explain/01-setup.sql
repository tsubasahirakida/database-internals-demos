DROP TABLE IF EXISTS orders;

SELECT setseed(0.42);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 第6章と同じ作り方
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

CREATE INDEX orders_user_id_idx ON orders (user_id);
CREATE INDEX orders_created_at_idx ON orders (created_at);

VACUUM ANALYZE orders;
