TRUNCATE users RESTART IDENTITY;

\echo '--- INSERT と同時に、採番された id と既定値を受け取る'
INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤')
RETURNING id, email, created_at;

\echo '--- DO NOTHING は、ぶつかった行を返さない'
INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤2')
ON CONFLICT (email) DO NOTHING
RETURNING id;

\echo '--- いまの行の場所（ctid）'
SELECT ctid, id, name FROM users;

\echo '--- DO UPDATE で同じ値を入れると、行は返るが書き換えが起きる'
INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤2')
ON CONFLICT (email) DO UPDATE SET email = EXCLUDED.email
RETURNING ctid, id, name;

\echo '--- DO SELECT（PostgreSQL 19 以降）'
INSERT INTO users (email, name) VALUES ('sato@example.com', '佐藤2')
ON CONFLICT (email) DO SELECT
RETURNING ctid, id, name, old.id IS NULL AS inserted;

INSERT INTO users (email, name) VALUES ('suzuki@example.com', '鈴木')
ON CONFLICT (email) DO SELECT
RETURNING ctid, id, name, old.id IS NULL AS inserted;

\echo '--- UPSERT：更新前後の名前を受け取る（old と new は PostgreSQL 18 以降）'
INSERT INTO users (email, name) VALUES
  ('sato@example.com', '佐藤 花子'),
  ('tanaka@example.com', '田中')
ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name
RETURNING id, old.name AS before, new.name AS after, old.id IS NULL AS inserted;

\echo '--- 値が変わるときだけ更新する'
INSERT INTO users (email, name) VALUES ('tanaka@example.com', '田中')
ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name
WHERE users.name IS DISTINCT FROM EXCLUDED.name
RETURNING id, name;

\echo '--- カウンタ：今の値は「テーブル名.列」、入れようとした値は EXCLUDED.列'
CREATE TEMPORARY TABLE page_views (path text PRIMARY KEY, n integer NOT NULL);
INSERT INTO page_views (path, n) VALUES ('/', 1)
ON CONFLICT (path) DO UPDATE SET n = page_views.n + EXCLUDED.n
RETURNING n;
INSERT INTO page_views (path, n) VALUES ('/', 1)
ON CONFLICT (path) DO UPDATE SET n = page_views.n + EXCLUDED.n
RETURNING n;

\echo '--- 1つの INSERT に同じキーが2回（エラーになるのが正しい）'
INSERT INTO users (email, name) VALUES
  ('ito@example.com', '伊藤'),
  ('ito@example.com', '伊藤2')
ON CONFLICT (email) DO UPDATE SET name = EXCLUDED.name;

\echo '--- 値上げして、前後の価格を受け取る'
UPDATE products SET price = price + 100
WHERE id IN (1, 2)
RETURNING name, old.price AS old_price, new.price AS new_price;

\echo '--- 削除した行を受け取る'
DELETE FROM products WHERE stock < 10
RETURNING id, name, stock;
