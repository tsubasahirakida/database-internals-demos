CREATE TABLE product_history (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  product_id bigint NOT NULL,
  op text NOT NULL,
  old_row jsonb,
  new_row jsonb,
  changed_at timestamptz NOT NULL DEFAULT now()
);

CREATE FUNCTION log_product_change() RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO product_history (product_id, op, old_row, new_row)
  VALUES (
    CASE WHEN TG_OP = 'DELETE' THEN OLD.id ELSE NEW.id END,
    TG_OP,
    CASE WHEN TG_OP <> 'INSERT' THEN to_jsonb(OLD) END,
    CASE WHEN TG_OP <> 'DELETE' THEN to_jsonb(NEW) END
  );
  RETURN NULL; -- AFTER トリガーの戻り値は使われない
END
$$;

CREATE TRIGGER products_log_change
AFTER INSERT OR UPDATE OR DELETE ON products
FOR EACH ROW
EXECUTE FUNCTION log_product_change();

INSERT INTO products (name, price, stock) VALUES ('付箋', 300, 20);
UPDATE products SET price = 320 WHERE name = '付箋';
DELETE FROM products WHERE name = '付箋';

SELECT op,
       old_row ->> 'price' AS old_price,
       new_row ->> 'price' AS new_price
FROM product_history
ORDER BY id;

-- TRUNCATE では、行ごとのトリガーは呼ばれない
CREATE TEMP TABLE backup AS SELECT * FROM products;
BEGIN;
TRUNCATE products;
SELECT count(*) AS history_rows FROM product_history;
ROLLBACK;

-- どんなトリガーが付いているかは、\d で分かる
\d products
