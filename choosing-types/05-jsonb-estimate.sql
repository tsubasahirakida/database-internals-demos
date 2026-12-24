-- JSONB の中の項目と、列：見積もりの行数
SELECT setseed(0.42);

CREATE TABLE items (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  color text NOT NULL,
  attrs jsonb NOT NULL
);

-- color は red が約半分。同じ値を列と attrs の両方に入れる
INSERT INTO items (color, attrs)
SELECT c, jsonb_build_object('color', c, 'sku', 'sku-' || g)
FROM (
  SELECT g, CASE WHEN random() < 0.5 THEN 'red' ELSE 'blue' END AS c
  FROM generate_series(1, 100000) AS g
) AS s;

ANALYZE items;

\echo '--- 列で絞る'
EXPLAIN (ANALYZE, COSTS ON, TIMING OFF, BUFFERS OFF, SUMMARY OFF)
SELECT * FROM items WHERE color = 'red';

\echo '--- jsonb の中の項目で絞る'
EXPLAIN (ANALYZE, COSTS ON, TIMING OFF, BUFFERS OFF, SUMMARY OFF)
SELECT * FROM items WHERE attrs ->> 'color' = 'red';

\echo '--- 式の統計を作ると、直る'
CREATE STATISTICS items_color_stats ON (attrs ->> 'color') FROM items;
ANALYZE items;
EXPLAIN (ANALYZE, COSTS ON, TIMING OFF, BUFFERS OFF, SUMMARY OFF)
SELECT * FROM items WHERE attrs ->> 'color' = 'red';
