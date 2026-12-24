-- 同じ注文を PostgreSQL で持つ。注文と明細は別のテーブルで、外部キーで結ぶ
SET client_min_messages = warning;
DROP TABLE IF EXISTS order_items, orders, products;

CREATE TABLE products (id integer PRIMARY KEY, name text NOT NULL, price integer NOT NULL);
CREATE TABLE orders (id integer PRIMARY KEY, user_id integer NOT NULL);
CREATE TABLE order_items (
  order_id integer NOT NULL REFERENCES orders,
  product_id integer NOT NULL REFERENCES products,
  quantity integer NOT NULL,
  unit_price integer NOT NULL
);

INSERT INTO products VALUES (1, 'keyboard', 9800), (2, 'mouse', 3200);
INSERT INTO orders VALUES (1, 42);
INSERT INTO order_items VALUES (1, 1, 1, 9800), (1, 2, 2, 3200);

SELECT o.id, o.user_id, p.name, i.quantity, i.unit_price
FROM orders o
JOIN order_items i ON i.order_id = o.id
JOIN products p ON p.id = i.product_id
WHERE o.id = 1
ORDER BY p.id;

-- 存在しない商品を指す明細は入らない
INSERT INTO order_items VALUES (1, 999999, 1, 100);
