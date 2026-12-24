DROP TABLE IF EXISTS access_logs;

-- 今から5分おきに過去へ10万件。約347日分
CREATE TABLE access_logs (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  created_at timestamptz NOT NULL,
  path text NOT NULL
);

INSERT INTO access_logs (created_at, path)
SELECT now() - n * interval '5 minutes', '/products/' || (n % 100)
FROM generate_series(1, 100000) AS n;

CREATE INDEX access_logs_created_at_idx ON access_logs (created_at);
VACUUM ANALYZE access_logs;

SELECT count(*) FROM access_logs \g /dev/null

-- now() - interval は、値の側を先に1回だけ計算できる
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM access_logs
WHERE created_at > now() - interval '7 days';

-- 同じ意味でも、列の側で足し算すると、インデックスが使えない
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM access_logs
WHERE created_at + interval '7 days' > now();

-- clock_timestamp() は行ごとに値が変わるので、インデックスの条件にできない
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM access_logs
WHERE created_at > clock_timestamp() - interval '7 days';

-- random() は行ごとに呼ばれる
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM access_logs WHERE random() < 0.0001;

-- 関数の区分を調べる。i = IMMUTABLE, s = STABLE, v = VOLATILE
SELECT p.oid::regprocedure AS function, p.provolatile
FROM pg_proc AS p
WHERE p.oid IN (
  'lower(text)'::regprocedure,
  'now()'::regprocedure,
  'clock_timestamp()'::regprocedure,
  'random()'::regprocedure,
  'date_trunc(text, timestamptz)'::regprocedure,
  'date_trunc(text, timestamp)'::regprocedure,
  'date_trunc(text, timestamptz, text)'::regprocedure,
  'date(timestamptz)'::regprocedure,
  'date(timestamp)'::regprocedure,
  'timezone(text, timestamptz)'::regprocedure
)
ORDER BY p.provolatile, 1;

-- created_at::date は date(timestamptz) を呼ぶので、STABLE
CREATE INDEX access_logs_date_idx ON access_logs ((created_at::date));
