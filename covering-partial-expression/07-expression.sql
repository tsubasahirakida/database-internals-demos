SET timezone = 'Asia/Tokyo';

CREATE INDEX users_lower_email_idx ON users (lower(email));
ANALYZE users;

SELECT * FROM users WHERE lower(email) = 'user42@example.com' \g /dev/null

\echo '--- lower(email) で探す'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM users WHERE lower(email) = 'user42@example.com';

\echo '--- 式が違うと使えない'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM users WHERE upper(email) = 'USER42@EXAMPLE.COM';

-- 削除していない利用者の中で、大文字小文字を区別せず一意にする
CREATE UNIQUE INDEX users_lower_email_active_idx ON users (lower(email))
WHERE deleted_at IS NULL;

\echo '--- 大文字小文字だけが違うアドレスは入らない'
INSERT INTO users (email) VALUES ('USER2@example.com');
DROP INDEX users_lower_email_active_idx;

\echo '--- timestamptz を date にする式は作れない'
CREATE INDEX orders_date_idx ON orders ((created_at::date));

\echo '--- タイムゾーンを指定すれば作れる'
CREATE INDEX orders_date_idx ON orders (((created_at AT TIME ZONE 'Asia/Tokyo')::date));
ANALYZE orders;

SELECT count(*) FROM orders
WHERE (created_at AT TIME ZONE 'Asia/Tokyo')::date = '2025-10-01' \g /dev/null

\echo '--- 同じ式で探す'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT count(*) FROM orders
WHERE (created_at AT TIME ZONE 'Asia/Tokyo')::date = '2025-10-01';

DROP INDEX orders_date_idx;
DROP INDEX users_lower_email_idx;
