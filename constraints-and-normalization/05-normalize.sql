-- 同じ事実を2か所に書くと、食い違う
\echo '--- 利用者の名前を注文にも持つ'
CREATE TABLE orders_wide (
  id integer PRIMARY KEY,
  user_id bigint NOT NULL,
  user_name text NOT NULL
);
INSERT INTO orders_wide VALUES (1, 1, 'Alice'), (2, 1, 'Alice');
UPDATE orders_wide SET user_name = 'Alicia' WHERE id = 1;
SELECT user_id, array_agg(DISTINCT user_name) AS names FROM orders_wide GROUP BY user_id;

\echo '--- 合計金額を注文に持つ'
ALTER TABLE orders ADD COLUMN total integer NOT NULL DEFAULT 0;
UPDATE orders SET total =
  (SELECT sum(quantity * unit_price) FROM order_items WHERE order_id = orders.id);
-- 明細を直したが、合計の更新を忘れた
UPDATE order_items SET quantity = 3 WHERE order_id = 1 AND product_id = 1;

SELECT o.id, o.total, sum(i.quantity * i.unit_price) AS items_total
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.id
GROUP BY o.id
HAVING o.total <> sum(i.quantity * i.unit_price);

\echo '--- 単価は重複ではない：商品の価格が変わっても、注文時の値が残る'
UPDATE products SET price = 150 WHERE id = 1;
SELECT p.price AS price_now, i.unit_price AS price_at_order
FROM order_items AS i
JOIN products AS p ON p.id = i.product_id
WHERE i.order_id = 1;
