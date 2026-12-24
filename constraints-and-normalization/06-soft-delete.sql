-- 論理削除の落とし穴と、代わりの形
DROP TABLE IF EXISTS invoices, accounts, deleted_accounts;
CREATE TABLE accounts (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email text NOT NULL UNIQUE,
  deleted_at timestamptz
);
CREATE TABLE invoices (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  account_id bigint NOT NULL REFERENCES accounts
);
INSERT INTO accounts (email) VALUES ('carol@example.com');

\echo '--- 削除の印を付けた後、同じアドレスで登録し直せない'
UPDATE accounts SET deleted_at = now() WHERE id = 1;
INSERT INTO accounts (email) VALUES ('carol@example.com');

\echo '--- 外部キーは、印の付いた親を区別しない'
INSERT INTO invoices (account_id) VALUES (1) RETURNING id, account_id;

\echo '--- 一意を「削除していない行」に限る。ON CONFLICT にも同じ WHERE が要る'
ALTER TABLE accounts DROP CONSTRAINT accounts_email_key;
CREATE UNIQUE INDEX accounts_email_live_key ON accounts (email) WHERE deleted_at IS NULL;
INSERT INTO accounts (email) VALUES ('carol@example.com') RETURNING id;
INSERT INTO accounts (email) VALUES ('carol@example.com')
ON CONFLICT (email) DO NOTHING;
INSERT INTO accounts (email) VALUES ('carol@example.com')
ON CONFLICT (email) WHERE deleted_at IS NULL DO NOTHING
RETURNING id;

\echo '--- 代わりの形：消した行を別のテーブルへ移す'
CREATE TABLE deleted_accounts (
  id bigint NOT NULL,
  email text NOT NULL,
  deleted_at timestamptz NOT NULL DEFAULT now()
);
-- 子がいる親は、外部キーが断る
WITH moved AS (DELETE FROM accounts WHERE id = 1 RETURNING id, email)
INSERT INTO deleted_accounts (id, email) SELECT id, email FROM moved;
-- 子がいない行は移せる
WITH moved AS (DELETE FROM accounts WHERE id = 3 RETURNING id, email)
INSERT INTO deleted_accounts (id, email) SELECT id, email FROM moved;
SELECT id, email FROM deleted_accounts;
