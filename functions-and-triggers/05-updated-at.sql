SET TimeZone = 'Asia/Tokyo';

CREATE FUNCTION set_updated_at() RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at := now();
  RETURN NEW;
END
$$;

CREATE TRIGGER products_set_updated_at
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- アプリが古い値を渡しても、トリガーが上書きする。RETURNING は書き換えた後の行を返す
UPDATE products
SET price = 220, updated_at = '2000-01-01'
WHERE id = 1
RETURNING name, price, updated_at;

-- 何も変わらない UPDATE でも、updated_at は進む
UPDATE products SET price = price WHERE id = 2
RETURNING name, updated_at;

EXPLAIN (ANALYZE, COSTS OFF, BUFFERS OFF)
UPDATE products SET stock = stock - 1 WHERE id = 1;

-- 値が変わったときだけ呼ぶ
DROP TRIGGER products_set_updated_at ON products;
CREATE TRIGGER products_set_updated_at
BEFORE UPDATE ON products
FOR EACH ROW
WHEN (OLD.name IS DISTINCT FROM NEW.name
  OR OLD.price IS DISTINCT FROM NEW.price
  OR OLD.stock IS DISTINCT FROM NEW.stock)
EXECUTE FUNCTION set_updated_at();

SELECT name, updated_at FROM products WHERE id = 3;
UPDATE products SET price = price WHERE id = 3 RETURNING name, updated_at;
