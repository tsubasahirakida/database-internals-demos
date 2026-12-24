\echo '--- GROUP BY：カテゴリーごとに1行にまとまる'
SELECT p.category, sum(i.quantity * i.unit_price) AS sales
FROM products AS p
JOIN order_items AS i ON i.product_id = p.id
GROUP BY p.category
ORDER BY p.category;

\echo '--- OVER：行はそのままで、カテゴリーの合計が添えられる'
SELECT p.category, p.name,
       i.quantity * i.unit_price AS sales,
       sum(i.quantity * i.unit_price) OVER (PARTITION BY p.category) AS category_sales
FROM products AS p
JOIN order_items AS i ON i.product_id = p.id
ORDER BY p.category, p.id;

\echo '--- 順位：row_number、rank、dense_rank'
WITH product_sales AS (
  SELECT p.category, p.name, sum(i.quantity * i.unit_price) AS sales
  FROM products AS p
  JOIN order_items AS i ON i.product_id = p.id
  GROUP BY p.id
)
SELECT category, name, sales,
       row_number() OVER w AS row_number,
       rank() OVER w AS rank,
       dense_rank() OVER w AS dense_rank
FROM product_sales
WINDOW w AS (PARTITION BY category ORDER BY sales DESC)
ORDER BY category, row_number;

\echo '--- WHERE にウィンドウ関数は書けない（エラーになるのが正しい）'
SELECT name FROM products
WHERE row_number() OVER (ORDER BY id) <= 3;

\echo '--- カテゴリーごとの上位3商品'
WITH product_sales AS (
  SELECT p.id, p.category, p.name, sum(i.quantity * i.unit_price) AS sales
  FROM products AS p
  JOIN order_items AS i ON i.product_id = p.id
  GROUP BY p.id
),
ranked AS (
  SELECT *, row_number() OVER (PARTITION BY category ORDER BY sales DESC, id) AS n
  FROM product_sales
)
SELECT category, name, sales, n
FROM ranked
WHERE n <= 3
ORDER BY category, n;
