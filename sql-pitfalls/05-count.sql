\pset null 'NULL'

\echo '--- 利用者ごとの注文数と金額'
SELECT u.name,
       count(*) AS count_star,
       count(o.id) AS count_order_id,
       sum(i.quantity * i.unit_price) AS total,
       coalesce(sum(i.quantity * i.unit_price), 0) AS total_or_zero
FROM users AS u
LEFT JOIN orders AS o ON o.user_id = u.id
LEFT JOIN order_items AS i ON i.order_id = o.id
GROUP BY u.id
ORDER BY u.id;

\echo '--- 利用者ごとの注文数（数えるのは注文の行）'
SELECT u.name, count(*) AS count_star, count(o.id) AS count_order_id
FROM users AS u
LEFT JOIN orders AS o ON o.user_id = u.id
GROUP BY u.id
ORDER BY u.id;

\echo '--- 支払い済みの注文数：条件を WHERE に書く'
SELECT u.name, count(o.id) AS paid_orders
FROM users AS u
LEFT JOIN orders AS o ON o.user_id = u.id
WHERE o.status = 'paid'
GROUP BY u.id
ORDER BY u.id;

\echo '--- 支払い済みの注文数：条件を ON に書く'
SELECT u.name, count(o.id) AS paid_orders
FROM users AS u
LEFT JOIN orders AS o ON o.user_id = u.id AND o.status = 'paid'
GROUP BY u.id
ORDER BY u.id;
