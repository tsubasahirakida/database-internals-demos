-- 価格がマイナスの商品は、CHECK 制約で断られる（エラーになるのが正しい）
INSERT INTO products (name, category, price, stock)
VALUES ('赤ペン', 'stationery', -100, 1);
