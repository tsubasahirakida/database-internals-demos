-- 日本の日付を返す関数を、SQL と PL/pgSQL で同じ中身にする
CREATE OR REPLACE FUNCTION order_day(ts timestamptz) RETURNS date
LANGUAGE sql IMMUTABLE
RETURN (ts AT TIME ZONE 'Asia/Tokyo')::date;

CREATE OR REPLACE FUNCTION order_day_plpgsql(ts timestamptz) RETURNS date
LANGUAGE plpgsql IMMUTABLE
AS $$
BEGIN
  RETURN (ts AT TIME ZONE 'Asia/Tokyo')::date;
END
$$;

-- インデックスは、関数を使わずに式で作る
CREATE INDEX orders_day_idx ON orders (((created_at AT TIME ZONE 'Asia/Tokyo')::date));
ANALYZE orders;

SELECT count(*) FROM orders \g /dev/null

EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders WHERE order_day(created_at) = '2025-03-01';

EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders WHERE order_day_plpgsql(created_at) = '2025-03-01';
