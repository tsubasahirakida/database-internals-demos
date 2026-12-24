-- 使い方: psql -v variant=none|row|statement
-- 10万行の UPDATE の時間と WAL の量を、トリガーなし、行ごと、文ごとで比べる
\set QUIET on
DROP TABLE IF EXISTS bulk, bulk_history;

CREATE TABLE bulk (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  status text NOT NULL
);
INSERT INTO bulk (status) SELECT 'pending' FROM generate_series(1, 100000);

CREATE TABLE bulk_history (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  bulk_id bigint NOT NULL,
  old_row jsonb NOT NULL,
  new_row jsonb NOT NULL
);

CREATE OR REPLACE FUNCTION log_bulk_row() RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO bulk_history (bulk_id, old_row, new_row)
  VALUES (NEW.id, to_jsonb(OLD), to_jsonb(NEW));
  RETURN NULL;
END
$$;

CREATE OR REPLACE FUNCTION log_bulk_statement() RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO bulk_history (bulk_id, old_row, new_row)
  SELECT n.id, to_jsonb(o), to_jsonb(n)
  FROM old_rows AS o
  JOIN new_rows AS n ON n.id = o.id;
  RETURN NULL;
END
$$;

SELECT :'variant' = 'row' AS is_row, :'variant' = 'statement' AS is_statement \gset

\if :is_row
  CREATE TRIGGER bulk_log AFTER UPDATE ON bulk
  FOR EACH ROW EXECUTE FUNCTION log_bulk_row();
\endif
\if :is_statement
  CREATE TRIGGER bulk_log AFTER UPDATE ON bulk
  REFERENCING OLD TABLE AS old_rows NEW TABLE AS new_rows
  FOR EACH STATEMENT EXECUTE FUNCTION log_bulk_statement();
\endif

VACUUM ANALYZE bulk;
CHECKPOINT;

SELECT pg_current_wal_lsn() AS before \gset
\timing on
UPDATE bulk SET status = 'paid';
\timing off
SELECT :'variant' AS variant,
       pg_size_pretty(pg_wal_lsn_diff(pg_current_wal_lsn(), :'before')) AS wal,
       (SELECT count(*) FROM bulk_history) AS history_rows;
