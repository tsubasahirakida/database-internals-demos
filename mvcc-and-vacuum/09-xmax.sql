-- xmax が 0 でなくても、行が消えたとは限らないことを見る
TRUNCATE products RESTART IDENTITY;
INSERT INTO products (name, stock) VALUES ('マグカップ', 30);

-- 1. 更新を取り消した場合
BEGIN;
UPDATE products SET stock = 0 WHERE id = 1;
ROLLBACK;
SELECT ctid, xmin, xmax, stock FROM products;

-- 2. 行をロックしただけの場合（FOR UPDATE は第14章）
BEGIN;
SELECT stock FROM products WHERE id = 1 FOR UPDATE;
COMMIT;
SELECT ctid, xmin, xmax, stock FROM products;
