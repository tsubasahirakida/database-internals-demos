-- MySQL 用。主キーの長さと並びで、インデックスの大きさがどう変わるか
DROP TABLE IF EXISTS users, users_long_key, users_random_key;

CREATE TABLE users (
  id BIGINT NOT NULL PRIMARY KEY,
  email VARCHAR(100) NOT NULL,
  name VARCHAR(100) NOT NULL,
  created_at DATETIME NOT NULL,
  UNIQUE KEY users_email (email),
  KEY users_created_at (created_at)
);

-- 主キーだけを36文字の文字列にした同じ形のテーブルを2つ作る
CREATE TABLE users_long_key LIKE users;
ALTER TABLE users_long_key MODIFY id CHAR(36) NOT NULL;
CREATE TABLE users_random_key LIKE users_long_key;

SET SESSION cte_max_recursion_depth = 100000;

INSERT INTO users (id, email, name, created_at)
WITH RECURSIVE s (i) AS (
  SELECT 1 UNION ALL SELECT i + 1 FROM s WHERE i < 100000
)
SELECT i, CONCAT('user', i, '@example.com'), CONCAT('user', i),
       TIMESTAMP('2025-01-01') + INTERVAL i * 300 SECOND
FROM s;

-- 36文字の主キーを、順番どおりに入れる
INSERT INTO users_long_key
SELECT LPAD(id, 36, '0'), email, name, created_at FROM users ORDER BY id;

-- 同じ行を、ばらばらの順に入れる（乱数の主キーを入れたのと同じ並びになる）
INSERT INTO users_random_key
SELECT LPAD(id, 36, '0'), email, name, created_at FROM users ORDER BY RAND(42);

ANALYZE TABLE users, users_long_key, users_random_key;

-- 統計のキャッシュを使わず、今の値を読む
SET SESSION information_schema_stats_expiry = 0;
SELECT table_name AS t,
       ROUND(data_length / 1024 / 1024, 1) AS clustered_mb,
       ROUND(index_length / 1024 / 1024, 1) AS secondary_mb
FROM information_schema.tables
WHERE table_schema = 'app' AND table_name LIKE 'users%'
ORDER BY t;

-- 二次インデックスは主キーの値を持っているので、id だけなら本体を読まない
EXPLAIN FORMAT=TREE
SELECT id FROM users WHERE created_at < '2025-01-01 01:00:00';
EXPLAIN FORMAT=TREE
SELECT id, name FROM users WHERE created_at < '2025-01-01 01:00:00';

SHOW VARIABLES WHERE Variable_name IN ('innodb_page_size', 'transaction_isolation', 'version');
