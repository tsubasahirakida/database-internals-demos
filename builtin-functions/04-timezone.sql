-- 同じ SQL を、接続のタイムゾーンだけ変えて実行する
SET TimeZone = 'UTC';
SELECT date_trunc('day', created_at) AS day, count(*)
FROM orders
GROUP BY 1
ORDER BY 1;

SET TimeZone = 'Asia/Tokyo';
SELECT date_trunc('day', created_at) AS day, count(*)
FROM orders
GROUP BY 1
ORDER BY 1;

-- 日本の日付で集計する。どのタイムゾーンの接続でも同じ結果になる
SET TimeZone = 'UTC';
SELECT (created_at AT TIME ZONE 'Asia/Tokyo')::date AS day_jst, count(*)
FROM orders
GROUP BY 1
ORDER BY 1;

-- date_trunc の第3引数でも、区切りに使うタイムゾーンを指定できる
SELECT date_trunc('day', created_at, 'Asia/Tokyo') AS day_start, count(*)
FROM orders
GROUP BY 1
ORDER BY 1;

-- 12月の注文を数える（UTC の接続）
SELECT count(*) AS by_session_tz
FROM orders
WHERE created_at >= '2026-12-01';

SELECT count(*) AS by_jst
FROM orders
WHERE created_at >= '2026-12-01 00:00+09';

-- AT TIME ZONE は、型によって向きが逆になる
SELECT timestamptz '2026-12-01 00:00+00' AT TIME ZONE 'Asia/Tokyo' AS from_timestamptz,
       timestamp   '2026-12-01 00:00'    AT TIME ZONE 'Asia/Tokyo' AS from_timestamp;

-- '+09' は POSIX 形式として解釈され、符号が逆になる
SELECT timestamptz '2026-12-01 00:00+00' AT TIME ZONE 'Asia/Tokyo' AS by_name,
       timestamptz '2026-12-01 00:00+00' AT TIME ZONE '+09' AS by_offset,
       timestamptz '2026-12-01 00:00+00' AT TIME ZONE interval '+09:00' AS by_interval;
