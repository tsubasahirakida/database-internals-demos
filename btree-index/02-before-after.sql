-- インデックスを作る前
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;

CREATE INDEX orders_user_id_idx ON orders (user_id);

-- 作った直後の1回目はインデックスの管理情報を読む分が混ざるので、先に空読みしておく
SELECT * FROM orders WHERE user_id = 42 \g /dev/null

-- インデックスを作った後
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE user_id = 42;

-- 主キーで1件
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM orders WHERE id = 500000;
