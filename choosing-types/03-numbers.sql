-- 数の型：float、numeric、整数
\echo '--- 0.1 + 0.2'
SELECT 0.1::float8 + 0.2::float8 AS float8_sum,
       0.1::numeric + 0.2::numeric AS numeric_sum,
       0.1::float8 + 0.2::float8 = 0.3 AS float8_eq,
       0.1::numeric + 0.2::numeric = 0.3 AS numeric_eq;

\echo '--- 0.01 円を 10000 回足す'
SELECT sum(0.01::float4) AS float4_sum,
       sum(0.01::float8) AS float8_sum,
       sum(0.01::numeric) AS numeric_sum
FROM generate_series(1, 10000);

\echo '--- integer の上限を超える'
SELECT 2147483647::integer + 1;

\echo '--- 税率を掛けるとき。整数どうしの割り算は切り捨て'
SELECT 1999 * 10 / 100 AS tax_int,
       round(1999 * 0.10) AS tax_round,
       floor(1999 * 0.10) AS tax_floor;

\echo '--- money 型は、設定（lc_monetary）の桁数に丸め、通貨の記号を付ける'
SHOW lc_monetary;
SELECT 1234.567::numeric::money;

\echo '--- 1件の大きさ'
SELECT pg_column_size(1999::integer) AS integer_bytes,
       pg_column_size(1999::bigint) AS bigint_bytes,
       pg_column_size(1999.00::numeric(12,2)) AS numeric_bytes;
