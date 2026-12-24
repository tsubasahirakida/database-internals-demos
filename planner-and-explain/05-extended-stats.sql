DROP TABLE IF EXISTS products;

-- subcategory が決まれば category も決まる（10分類 × 10小分類）
CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  category text NOT NULL,
  subcategory text NOT NULL
);

INSERT INTO products (category, subcategory)
SELECT
  'c' || ((n % 100) / 10),
  's' || (n % 100)
FROM generate_series(1, 100000) AS n;

ANALYZE products;

\echo '--- 拡張統計なし'
EXPLAIN (ANALYZE, TIMING OFF, BUFFERS OFF)
SELECT * FROM products WHERE category = 'c4' AND subcategory = 's42';

CREATE STATISTICS products_category_stats (dependencies)
  ON category, subcategory FROM products;
ANALYZE products;

\echo '--- 拡張統計あり'
EXPLAIN (ANALYZE, TIMING OFF, BUFFERS OFF)
SELECT * FROM products WHERE category = 'c4' AND subcategory = 's42';
