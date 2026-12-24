SET client_min_messages = warning;
DROP TABLE IF EXISTS counters, doctors;

CREATE TABLE counters (
  id integer PRIMARY KEY,
  n integer NOT NULL
);
INSERT INTO counters (id, n) VALUES (1, 10);

-- 当直表。「当直は最低1人」が守りたい約束
CREATE TABLE doctors (
  id integer PRIMARY KEY,
  name text NOT NULL,
  on_call boolean NOT NULL
);
INSERT INTO doctors (id, name, on_call) VALUES
  (1, '佐藤', true),
  (2, '鈴木', true);
