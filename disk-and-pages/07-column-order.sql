-- 同じ4つの値でも、並べる順で大きさが変わる
SELECT
  pg_column_size(row(true, 1::bigint, true, 1::bigint)) AS bool_first,
  pg_column_size(row(1::bigint, 1::bigint, true, true)) AS bigint_first;
