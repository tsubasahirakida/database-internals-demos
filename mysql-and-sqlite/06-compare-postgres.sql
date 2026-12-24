-- PostgreSQL：大文字と小文字
SET client_min_messages = warning;
DROP TABLE IF EXISTS members;
CREATE TABLE members (email text NOT NULL UNIQUE);

SELECT 'Abc' = 'abc' AS same;
INSERT INTO members VALUES ('sato@example.com');
INSERT INTO members VALUES ('Sato@example.com');
SELECT * FROM members;
