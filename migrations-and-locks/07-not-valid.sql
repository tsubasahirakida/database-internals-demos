\set VERBOSITY verbose
\set ECHO queries

-- 違反する行を1つ混ぜておく
INSERT INTO orders (user_id, status, quantity) VALUES (1, 'pending', 0);

ALTER TABLE orders ADD CONSTRAINT orders_quantity_check CHECK (quantity > 0) NOT VALID;
-- 足した後の書き込みは、すぐに検査される
INSERT INTO orders (user_id, status, quantity) VALUES (1, 'pending', 0);
-- 前からある行は、VALIDATE で調べる
ALTER TABLE orders VALIDATE CONSTRAINT orders_quantity_check;
UPDATE orders SET quantity = 1 WHERE quantity = 0;
ALTER TABLE orders VALIDATE CONSTRAINT orders_quantity_check;

-- 同じトランザクションで VALIDATE まで行うと、ADD のロックが残る
BEGIN;
ALTER TABLE orders ADD CONSTRAINT orders_user_check CHECK (user_id > 0) NOT VALID;
ALTER TABLE orders VALIDATE CONSTRAINT orders_user_check;
SELECT mode FROM pg_locks WHERE relation = 'orders'::regclass AND pid = pg_backend_pid() ORDER BY mode;
ROLLBACK;

-- NOT NULL を後から付ける（17 以前でも使える手順）
\timing on
ALTER TABLE orders ADD CONSTRAINT orders_memo_check CHECK (memo IS NOT NULL) NOT VALID;
ALTER TABLE orders VALIDATE CONSTRAINT orders_memo_check;
ALTER TABLE orders ALTER COLUMN memo SET NOT NULL;
ALTER TABLE orders DROP CONSTRAINT orders_memo_check;

-- CHECK がない列は、SET NOT NULL が全行を調べる（このファイルで足した行の NULL を先に埋める）
UPDATE orders SET shipped_at = created_at AT TIME ZONE 'Asia/Tokyo' WHERE shipped_at IS NULL;
ALTER TABLE orders ALTER COLUMN shipped_at SET NOT NULL;
