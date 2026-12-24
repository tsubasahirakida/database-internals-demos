DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS users;

SELECT setseed(0.42);

CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id bigint NOT NULL,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

-- 第6章と同じデータ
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

VACUUM ANALYZE orders;

CREATE TABLE users (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email text NOT NULL,
  deleted_at timestamptz
);

-- メールアドレスは、大文字を混ぜて登録されている想定
INSERT INTO users (email)
SELECT 'User' || n || '@Example.com' FROM generate_series(1, 10000) AS n;

VACUUM ANALYZE users;
