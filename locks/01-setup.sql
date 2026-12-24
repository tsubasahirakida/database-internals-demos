SET client_min_messages = warning;
DROP TABLE IF EXISTS counters, purchases, reservations, products, accounts, jobs, user_coupons;

CREATE TABLE counters (
  id integer PRIMARY KEY,
  n integer NOT NULL,
  version integer NOT NULL DEFAULT 1
);
INSERT INTO counters (id, n) VALUES (1, 0);

-- 守り方の違いを見るため、ここでは CHECK (stock >= 0) を付けない
CREATE TABLE products (
  id integer PRIMARY KEY,
  name text NOT NULL,
  stock integer NOT NULL,
  version integer NOT NULL DEFAULT 1
);
INSERT INTO products (id, name, stock) VALUES (1, 'デスクライト', 1);

CREATE TABLE purchases (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  product_id integer NOT NULL REFERENCES products (id),
  buyer text NOT NULL
);

CREATE TABLE accounts (
  id integer PRIMARY KEY,
  balance integer NOT NULL CHECK (balance >= 0)
);
INSERT INTO accounts (id, balance) VALUES (1, 1000), (2, 1000);

CREATE TABLE jobs (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  payload text NOT NULL,
  status text NOT NULL DEFAULT 'ready'
);
INSERT INTO jobs (payload) VALUES ('mail-1'), ('mail-2'), ('mail-3');

CREATE TABLE user_coupons (
  user_id integer NOT NULL,
  code text NOT NULL
);
