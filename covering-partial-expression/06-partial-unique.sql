-- 削除していない利用者の中でだけ、メールアドレスを一意にする
CREATE UNIQUE INDEX users_email_active_idx ON users (email)
WHERE deleted_at IS NULL;

\echo '--- 有効な利用者と同じアドレスは入らない'
INSERT INTO users (email) VALUES ('User1@Example.com');

\echo '--- 論理削除した後なら、入る'
UPDATE users SET deleted_at = now() WHERE id = 1;
INSERT INTO users (email) VALUES ('User1@Example.com');

SELECT id, email, deleted_at IS NOT NULL AS deleted
FROM users WHERE email = 'User1@Example.com' ORDER BY id;
