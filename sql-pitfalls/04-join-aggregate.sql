\echo '--- 注文1の、明細と支払いを同時に結合する'
SELECT o.id AS order_id, i.product_id, i.quantity * i.unit_price AS item_total,
       p.method, p.amount
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.id
JOIN payments AS p ON p.order_id = o.id
WHERE o.id = 1
ORDER BY i.product_id, p.id;

\echo '--- 注文ごとの合計（間違い）'
SELECT o.id,
       sum(i.quantity * i.unit_price) AS item_total,
       sum(p.amount) AS paid_total
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.id
JOIN payments AS p ON p.order_id = o.id
GROUP BY o.id
ORDER BY o.id;

\echo '--- DISTINCT を付ける（これも間違い）'
SELECT o.id,
       sum(DISTINCT i.quantity * i.unit_price) AS item_total,
       sum(DISTINCT p.amount) AS paid_total
FROM orders AS o
JOIN order_items AS i ON i.order_id = o.id
JOIN payments AS p ON p.order_id = o.id
GROUP BY o.id
ORDER BY o.id;

\echo '--- 先に集約してから結合する'
SELECT o.id, i.item_total, p.paid_total
FROM orders AS o
JOIN (
  SELECT order_id, sum(quantity * unit_price) AS item_total
  FROM order_items
  GROUP BY order_id
) AS i ON i.order_id = o.id
JOIN (
  SELECT order_id, sum(amount) AS paid_total
  FROM payments
  GROUP BY order_id
) AS p ON p.order_id = o.id
ORDER BY o.id;
