-- MySQL：大文字と小文字
DROP TABLE IF EXISTS members;
CREATE TABLE members (email VARCHAR(100) NOT NULL UNIQUE);

SELECT 'Abc' = 'abc' AS same;
INSERT INTO members VALUES ('sato@example.com');
INSERT INTO members VALUES ('Sato@example.com');
