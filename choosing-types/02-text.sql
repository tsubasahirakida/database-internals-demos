-- 文字列の型：text、varchar(n)、char(n)
CREATE TABLE names (
  t text,
  v varchar(100),
  c char(100)
);
INSERT INTO names VALUES ('りんご', 'りんご', 'りんご');

\echo '--- 同じ値の大きさ'
SELECT pg_column_size(t) AS text_bytes,
       pg_column_size(v) AS varchar_bytes,
       pg_column_size(c) AS char_bytes,
       length(t) AS t_len,
       length(c) AS c_len,
       octet_length(c) AS c_octets
FROM names;

\echo '--- varchar(n) は超えるとエラー。n は文字数'
CREATE TABLE coupons (code varchar(5) NOT NULL);
INSERT INTO coupons VALUES ('ごごごごご');
INSERT INTO coupons VALUES ('ABCDEF');

\echo '--- ただし、末尾の空白の超過分は黙って切られ、明示のキャストも黙って切る'
INSERT INTO coupons VALUES ('ABCDE   ');
INSERT INTO coupons VALUES ('ABCDEFGH'::varchar(5));
SELECT code, length(code) FROM coupons;

\echo '--- text と CHECK：制約に名前が付き、上限を後から差し替えられる'
CREATE TABLE products (
  name text NOT NULL,
  CONSTRAINT products_name_length CHECK (char_length(name) <= 5)
);
INSERT INTO products VALUES ('ABCDEF');
ALTER TABLE products DROP CONSTRAINT products_name_length;
ALTER TABLE products ADD CONSTRAINT products_name_length CHECK (char_length(name) <= 100);
INSERT INTO products VALUES ('ABCDEF');
SELECT * FROM products;

\echo '--- varchar(n) を広げても、テーブルは書き直されない（ファイルが変わらない）'
SELECT pg_relation_filepath('coupons') AS before;
ALTER TABLE coupons ALTER COLUMN code TYPE varchar(10);
SELECT pg_relation_filepath('coupons') AS after;
