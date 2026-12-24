-- 乱数のベクトル1万件。意味のある埋め込みではない
CREATE EXTENSION IF NOT EXISTS vector;

DROP TABLE IF EXISTS items, queries;
CREATE TABLE items (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  category integer NOT NULL,
  embedding vector(128) NOT NULL
);
-- 検索に使う側のベクトル20本
CREATE TABLE queries (
  id integer PRIMARY KEY,
  embedding vector(128) NOT NULL
);

SELECT setseed(0.42);

-- WHERE i > 0 は、行ごとに乱数を作り直させるため
INSERT INTO items (category, embedding)
SELECT i % 100,
       (SELECT array_agg(random() - 0.5) FROM generate_series(1, 128) WHERE i > 0)::vector
FROM generate_series(1, 10000) AS i;

INSERT INTO queries
SELECT i,
       (SELECT array_agg(random() - 0.5) FROM generate_series(1, 128) WHERE i > 0)::vector
FROM generate_series(1, 20) AS i;

ANALYZE items;
