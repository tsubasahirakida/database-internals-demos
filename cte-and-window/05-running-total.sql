\pset null 'NULL'

\echo '--- 累計：枠を書かない（RANGE）と ROWS'
SELECT id, sold_on, amount,
       sum(amount) OVER (ORDER BY sold_on) AS range_total,
       sum(amount) OVER (ORDER BY sold_on, id ROWS UNBOUNDED PRECEDING) AS rows_total
FROM sales
ORDER BY sold_on, id;

\echo '--- last_value は、枠の終わりを見る'
SELECT id, amount,
       last_value(amount) OVER (ORDER BY id) AS default_frame,
       last_value(amount) OVER (
         ORDER BY id
         ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS whole_frame
FROM sales
ORDER BY id;

\echo '--- 前の日との差（lag）'
WITH daily AS (
  SELECT sold_on, sum(amount) AS total FROM sales GROUP BY sold_on
)
SELECT sold_on, total,
       total - lag(total) OVER (ORDER BY sold_on) AS diff
FROM daily
ORDER BY sold_on;

\echo '--- 売上のない日を 0 で埋めてから lag'
WITH daily AS (
  SELECT d::date AS sold_on, coalesce(sum(s.amount), 0) AS total
  FROM generate_series(date '2026-12-01', date '2026-12-05', interval '1 day') AS d
  LEFT JOIN sales AS s ON s.sold_on = d::date
  GROUP BY d
)
SELECT sold_on, total,
       total - lag(total) OVER (ORDER BY sold_on) AS diff
FROM daily
ORDER BY sold_on;

\echo '--- WHERE で絞ると、lag の見える行も減る'
SELECT sold_on, amount, lag(amount) OVER (ORDER BY sold_on, id) AS prev
FROM sales
WHERE sold_on >= '2026-12-04'
ORDER BY sold_on, id;

\echo '--- 先に lag を計算してから、外で絞る'
SELECT sold_on, amount, prev
FROM (
  SELECT id, sold_on, amount, lag(amount) OVER (ORDER BY sold_on, id) AS prev
  FROM sales
) AS s
WHERE sold_on >= '2026-12-04'
ORDER BY sold_on, id;
