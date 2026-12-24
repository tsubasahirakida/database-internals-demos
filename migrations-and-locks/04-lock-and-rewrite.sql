-- 文を1つ実行し、orders に取ったロックと、ファイルが作り直されたかを調べてから、取り消す
CREATE OR REPLACE FUNCTION try_ddl(
  ddl text,
  OUT lock_mode text,
  OUT rewritten boolean,
  OUT ms numeric
) LANGUAGE plpgsql AS $$
DECLARE
  old_file oid := pg_relation_filenode('orders');
  started timestamptz := clock_timestamp();
BEGIN
  BEGIN
    EXECUTE ddl;
    ms := round(extract(epoch FROM clock_timestamp() - started) * 1000, 1);
    rewritten := pg_relation_filenode('orders') <> old_file;
    SELECT string_agg(mode, ', ' ORDER BY mode) INTO lock_mode
    FROM pg_locks
    WHERE relation = 'orders'::regclass AND pid = pg_backend_pid();
    -- わざと失敗させて、ここまでの変更を取り消す
    RAISE EXCEPTION USING ERRCODE = 'P9999';
  EXCEPTION WHEN SQLSTATE 'P9999' THEN
    NULL;
  END;
END $$;

SELECT d.ddl, t.*
FROM (VALUES
  (1,  'ALTER TABLE orders ADD COLUMN c1 text'),
  (2,  'ALTER TABLE orders ADD COLUMN c2 integer NOT NULL DEFAULT 0'),
  (3,  'ALTER TABLE orders ADD COLUMN c3 timestamptz DEFAULT now()'),
  (4,  'ALTER TABLE orders ADD COLUMN c4 uuid DEFAULT gen_random_uuid()'),
  (5,  'ALTER TABLE orders ADD COLUMN c5 integer GENERATED ALWAYS AS (quantity * 2) STORED'),
  (6,  'ALTER TABLE orders ADD COLUMN c6 integer GENERATED ALWAYS AS (quantity * 2) VIRTUAL'),
  (7,  'ALTER TABLE orders ALTER COLUMN quantity TYPE bigint'),
  (8,  'ALTER TABLE orders ALTER COLUMN memo TYPE varchar(100)'),
  (9,  'ALTER TABLE orders ALTER COLUMN memo TYPE text'),
  (10, 'ALTER TABLE orders ALTER COLUMN memo TYPE varchar(10)'),
  (11, 'SET LOCAL timezone = ''UTC''; ALTER TABLE orders ALTER COLUMN shipped_at TYPE timestamptz'),
  (12, 'SET LOCAL timezone = ''Asia/Tokyo''; ALTER TABLE orders ALTER COLUMN shipped_at TYPE timestamptz'),
  (13, 'ALTER TABLE orders DROP COLUMN memo'),
  (14, 'ALTER TABLE orders RENAME COLUMN status TO state'),
  (15, 'ALTER TABLE orders ADD CONSTRAINT c CHECK (quantity > 0)'),
  (16, 'ALTER TABLE orders ADD CONSTRAINT c CHECK (quantity > 0) NOT VALID'),
  (17, 'ALTER TABLE orders ADD CONSTRAINT f FOREIGN KEY (user_id) REFERENCES users (id)'),
  (18, 'ALTER TABLE orders ADD CONSTRAINT f FOREIGN KEY (user_id) REFERENCES users (id) NOT VALID'),
  (19, 'CREATE INDEX orders_user_id_idx ON orders (user_id)')
) AS d (no, ddl)
CROSS JOIN LATERAL try_ddl(d.ddl) AS t
ORDER BY d.no;
