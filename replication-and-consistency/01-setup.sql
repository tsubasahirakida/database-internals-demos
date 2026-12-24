-- プライマリで実行する。待機系には、WAL を通して同じ内容ができる
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  status text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO orders (status) SELECT 'paid' FROM generate_series(1, 1000);
