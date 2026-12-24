DROP TABLE IF EXISTS orders, coupons;

CREATE TABLE coupons (
  code text PRIMARY KEY,
  discount integer NOT NULL
);
INSERT INTO coupons VALUES ('WELCOME', 500), ('SPRING', 300), ('SUMMER', 200);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
INSERT INTO orders (user_id, status)
SELECT 1 + n % 10000, 'paid' FROM generate_series(1, 1000000) AS n;

SELECT pg_size_pretty(pg_database_size('app')) AS database_size;
