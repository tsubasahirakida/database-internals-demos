-- PostgreSQL：同じ手順
SET client_min_messages = warning;
DROP TABLE IF EXISTS notes, coupons;
CREATE TABLE notes (body text);

BEGIN;
INSERT INTO notes VALUES ('before ddl');
CREATE TABLE coupons (code text);
ROLLBACK;

SELECT to_regclass('coupons') AS coupons;
SELECT * FROM notes;
