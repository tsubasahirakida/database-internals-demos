\pset null 'NULL'
SET TimeZone = 'Asia/Tokyo';

-- 状態ごとの件数を、1回の走査で横に並べる
SELECT count(*) AS total,
       count(*) FILTER (WHERE status = 'paid') AS paid,
       count(*) FILTER (WHERE status = 'shipped') AS shipped,
       count(*) FILTER (WHERE status = 'pending') AS pending,
       count(*) FILTER (WHERE status = 'cancelled') AS cancelled
FROM orders;

-- 注文と明細を、1回の問い合わせで入れ子の JSON にする（明細のない注文は 6）
SELECT o.id,
       jsonb_agg(
         jsonb_build_object('product_id', i.product_id, 'quantity', i.quantity)
         ORDER BY i.product_id
       ) AS items
FROM orders AS o
LEFT JOIN order_items AS i ON i.order_id = o.id
WHERE o.id IN (1, 6)
GROUP BY o.id
ORDER BY o.id;

-- 明細のない行を除き、0件は [] にする
SELECT o.id,
       COALESCE(
         jsonb_agg(
           jsonb_build_object('product_id', i.product_id, 'quantity', i.quantity)
           ORDER BY i.product_id
         ) FILTER (WHERE i.order_id IS NOT NULL),
         '[]'
       ) AS items
FROM orders AS o
LEFT JOIN order_items AS i ON i.order_id = o.id
WHERE o.id IN (1, 6)
GROUP BY o.id
ORDER BY o.id;
