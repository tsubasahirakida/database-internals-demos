-- 外部キーがないときと、あるとき。ON DELETE の違い
\echo '--- 外部キーなし：親を消すと、子が残る'
CREATE TABLE teams (id integer PRIMARY KEY);
CREATE TABLE members_loose (id integer PRIMARY KEY, team_id integer NOT NULL);
INSERT INTO teams VALUES (1);
INSERT INTO members_loose VALUES (10, 1);
DELETE FROM teams WHERE id = 1;
SELECT m.id AS member_id, m.team_id, t.id AS team_found
FROM members_loose AS m
LEFT JOIN teams AS t ON t.id = m.team_id;

\echo '--- 既定（NO ACTION）：参照されている親は消せない'
DELETE FROM users WHERE id = 1;

\echo '--- RESTRICT：エラーコードは 23001（PostgreSQL 18 以降）'
CREATE TABLE plans (id integer PRIMARY KEY);
CREATE TABLE subscriptions (plan_id integer NOT NULL REFERENCES plans ON DELETE RESTRICT);
INSERT INTO plans VALUES (1);
INSERT INTO subscriptions VALUES (1);
\set VERBOSITY verbose
DELETE FROM plans WHERE id = 1;
\set VERBOSITY default

\echo '--- CASCADE：注文を消すと、明細も消える'
BEGIN;
SELECT count(*) AS items_before FROM order_items WHERE order_id = 1;
DELETE FROM orders WHERE id = 1;
SELECT count(*) AS items_after FROM order_items WHERE order_id = 1;
ROLLBACK;

\echo '--- 外部キーの列が NULL なら、確認されない'
CREATE TABLE coupons (id integer PRIMARY KEY, user_id bigint REFERENCES users);
INSERT INTO coupons VALUES (1, NULL);
SELECT * FROM coupons;
