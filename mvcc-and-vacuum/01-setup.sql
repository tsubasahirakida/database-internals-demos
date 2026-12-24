CREATE EXTENSION IF NOT EXISTS pageinspect;

DROP TABLE IF EXISTS products;

CREATE TABLE products (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL,
  stock integer NOT NULL
)
-- デモ専用。途中で自動の VACUUM が走ると、ページの中身が変わってしまうため止める
WITH (autovacuum_enabled = off);

INSERT INTO products (name, stock) VALUES
  ('マグカップ', 30),
  ('ノート', 100);
