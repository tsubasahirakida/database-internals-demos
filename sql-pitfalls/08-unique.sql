\pset null 'NULL'

-- お気に入り。色を選ばない商品では color が NULL
DROP TABLE IF EXISTS favorites;
CREATE TABLE favorites (
  user_id bigint NOT NULL,
  product_id bigint NOT NULL,
  color text,
  UNIQUE (user_id, product_id, color)
);

INSERT INTO favorites VALUES (1, 1, NULL);
INSERT INTO favorites VALUES (1, 1, NULL);
SELECT * FROM favorites;

\echo '--- NULLS NOT DISTINCT（PostgreSQL 15 以降）'
DROP TABLE favorites;
CREATE TABLE favorites (
  user_id bigint NOT NULL,
  product_id bigint NOT NULL,
  color text,
  UNIQUE NULLS NOT DISTINCT (user_id, product_id, color)
);

INSERT INTO favorites VALUES (1, 1, NULL);
INSERT INTO favorites VALUES (1, 1, NULL);
