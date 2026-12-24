DROP TABLE IF EXISTS orders;

SELECT setseed(0.42);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- user_id は 1〜10000（1人あたり約100件）。status は paid が約60%
INSERT INTO orders (user_id, status)
SELECT
  1 + (random() * 9999)::integer,
  CASE
    WHEN r < 0.6 THEN 'paid'
    WHEN r < 0.9 THEN 'shipped'
    WHEN r < 0.97 THEN 'pending'
    ELSE 'cancelled'
  END
FROM (SELECT random() AS r FROM generate_series(1, 1000000)) AS s;

VACUUM ANALYZE orders;

SELECT status, count(*) FROM orders GROUP BY status ORDER BY count(*) DESC;
