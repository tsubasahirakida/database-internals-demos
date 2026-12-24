CREATE TABLE tax_rates (
  id integer PRIMARY KEY,
  rate numeric NOT NULL
);
INSERT INTO tax_rates VALUES (1, 0.08);

-- テーブルを読むのに IMMUTABLE と宣言する（嘘の宣言）
CREATE FUNCTION price_with_tax(price integer) RETURNS integer
LANGUAGE plpgsql IMMUTABLE
AS $$
BEGIN
  -- インデックスを作る間は search_path が制限されるので、スキーマ名を付ける
  RETURN (SELECT floor(price * (1 + rate))::integer FROM public.tax_rates WHERE id = 1);
END
$$;

CREATE INDEX products_price_with_tax_idx ON products (price_with_tax(price));

UPDATE tax_rates SET rate = 0.10 WHERE id = 1;

-- 税率を変えた後で、税込み 220 円（200 × 1.10）の商品を探す
SET enable_seqscan = off;
EXPLAIN (COSTS OFF) SELECT name FROM products WHERE price_with_tax(price) = 220;
SELECT name FROM products WHERE price_with_tax(price) = 220;
SELECT name FROM products WHERE price_with_tax(price) = 216;

SET enable_seqscan = on;
SET enable_indexscan = off;
SET enable_bitmapscan = off;
SELECT name FROM products WHERE price_with_tax(price) = 220;
SELECT name, price_with_tax(price) FROM products WHERE price_with_tax(price) = 216;

RESET enable_indexscan;
RESET enable_bitmapscan;
DROP INDEX products_price_with_tax_idx;
