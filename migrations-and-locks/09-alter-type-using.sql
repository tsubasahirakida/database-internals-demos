-- 日本時間で書かれた timestamp の列を、USING で解釈を指定して変える（テーブルは書き直しになる）
\timing on
SHOW timezone;
SELECT pg_relation_filepath('orders');
SELECT shipped_at FROM orders WHERE id = 1;

ALTER TABLE orders
  ALTER COLUMN shipped_at TYPE timestamptz
  USING shipped_at AT TIME ZONE 'Asia/Tokyo';

SELECT pg_relation_filepath('orders');
SET timezone = 'Asia/Tokyo';
SELECT shipped_at FROM orders WHERE id = 1;
