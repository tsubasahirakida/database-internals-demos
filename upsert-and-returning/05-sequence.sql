TRUNCATE users RESTART IDENTITY;

INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤');

-- 同じ人の UPSERT を3回（3回とも UPDATE になる）
INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤 花子')
ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name;
INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤 花子')
ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name;
INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤 花子')
ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name;

-- 取り消した INSERT
BEGIN;
INSERT INTO users (email, name) VALUES ('suzuki@example.com', '鈴木');
ROLLBACK;

INSERT INTO users (email, name) VALUES ('takahashi@example.com', '高橋');

SELECT id, name FROM users ORDER BY id;
