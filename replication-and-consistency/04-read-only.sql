-- 待機系で実行する。3つともエラーになる
INSERT INTO orders (status) VALUES ('paid');

SELECT * FROM orders WHERE id = 1 FOR UPDATE;

BEGIN ISOLATION LEVEL SERIALIZABLE;
