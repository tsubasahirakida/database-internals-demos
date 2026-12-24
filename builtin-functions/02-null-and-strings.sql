\pset null 'NULL'

-- || は NULL が1つあると全体が NULL。concat_ws は NULL を飛ばす
SELECT name,
       name || '（' || nickname || '）' AS joined,
       concat_ws(' / ', name, nickname) AS concat_ws,
       COALESCE(nickname, name) AS display1,
       COALESCE(NULLIF(nickname, ''), name) AS display2
FROM users
ORDER BY id;

-- 正規化してから比べる
SELECT email,
       lower(trim(email)) AS normalized,
       split_part(lower(trim(email)), '@', 2) AS domain
FROM users
ORDER BY id;

-- GREATEST と LEAST は NULL を無視する
SELECT GREATEST(100, NULL, 300) AS greatest, LEAST(100, NULL, 300) AS least;

-- 在庫が 0 の商品で割ると、エラーになる
SELECT name, price / stock AS per_stock FROM products;

-- NULLIF で 0 を NULL にすると、結果が NULL になる
SELECT name, price / NULLIF(stock, 0) AS per_stock FROM products ORDER BY id;
