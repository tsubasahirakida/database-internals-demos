-- 何も指定しないと VIRTUAL（PostgreSQL 18 以降）
ALTER TABLE products ADD COLUMN stock_value integer
  GENERATED ALWAYS AS (price * stock);

SELECT name, price, stock, stock_value FROM products ORDER BY id;

-- 生成列には、値を書き込めない
UPDATE products SET stock_value = 0 WHERE id = 1;

-- VIRTUAL の列には、インデックスを付けられない
CREATE INDEX products_stock_value_idx ON products (stock_value);

ALTER TABLE products DROP COLUMN stock_value;
ALTER TABLE products ADD COLUMN stock_value integer
  GENERATED ALWAYS AS (price * stock) STORED;
CREATE INDEX products_stock_value_idx ON products (stock_value);

-- 式には IMMUTABLE な関数だけが書ける
ALTER TABLE orders ADD COLUMN ordered_on date
  GENERATED ALWAYS AS (created_at::date) STORED;

\d products
