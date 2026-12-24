-- 決まった値の集合：enum 型
CREATE TYPE order_status AS ENUM ('pending', 'paid', 'shipped');
CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  status order_status NOT NULL
);
INSERT INTO orders (status) VALUES ('pending');

\echo '--- ない値は入らない'
INSERT INTO orders (status) VALUES ('payed');

\echo '--- 足すことはできる。足したトランザクションの中では、まだ使えない'
BEGIN;
ALTER TYPE order_status ADD VALUE 'cancelled';
INSERT INTO orders (status) VALUES ('cancelled');
ROLLBACK;

\echo '--- 名前は変えられる'
ALTER TYPE order_status RENAME VALUE 'shipped' TO 'sent';

\echo '--- 値を消す構文はない'
ALTER TYPE order_status DROP VALUE 'sent';
