DROP TABLE IF EXISTS orders, items, bookings, places;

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

-- 商品10万件。属性は JSONB、タグは配列。名前の2000件に1件は「抹茶碗」
CREATE TABLE items (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  attrs jsonb NOT NULL,
  tags text[] NOT NULL
);

INSERT INTO items (name, attrs, tags)
SELECT
  CASE WHEN n % 2000 = 0 THEN '抹茶碗 ' ELSE 'マグカップ ' END
    || substr(md5(n::text), 1, 10),
  jsonb_build_object(
    'color', (ARRAY['red','blue','green','white','black'])[1 + (random() * 4)::integer],
    'brand', 'brand-' || (1 + (random() * 999)::integer),
    'stock', (random() * 100)::integer
  ),
  CASE WHEN n % 100 = 0 THEN ARRAY['sale','new'] ELSE ARRAY['regular'] END
FROM generate_series(1, 100000) AS n;

-- 予約10万件。開始は2025年の1年間のどこか、長さは1〜3時間
CREATE TABLE bookings (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  during tstzrange NOT NULL
);

INSERT INTO bookings (during)
SELECT tstzrange(s, s + (1 + (random() * 2)::integer) * interval '1 hour')
FROM (
  SELECT timestamptz '2025-01-01 00:00+09' + random() * interval '365 days' AS s
  FROM generate_series(1, 100000)
) AS t;

-- 地点10万件（0〜1000の平面）
CREATE TABLE places (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  location point NOT NULL
);

INSERT INTO places (location)
SELECT point(random() * 1000, random() * 1000) FROM generate_series(1, 100000);

VACUUM ANALYZE;
