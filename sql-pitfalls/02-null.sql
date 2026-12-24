-- NULL は空白で表示されると見分けにくいので、文字で表示する
\pset null 'NULL'

SELECT name, referrer_id FROM users ORDER BY id;

\echo '--- 佐藤（id = 1）の紹介ではない人：<>'
SELECT name, referrer_id FROM users
WHERE referrer_id <> 1
ORDER BY id;

\echo '--- 佐藤の紹介ではない人：IS DISTINCT FROM'
SELECT name, referrer_id FROM users
WHERE referrer_id IS DISTINCT FROM 1
ORDER BY id;

\echo '--- 比較と論理演算の結果'
SELECT
  NULL = NULL AS "NULL = NULL",
  1 <> NULL AS "1 <> NULL",
  false AND NULL AS "false AND NULL",
  true AND NULL AS "true AND NULL",
  true OR NULL AS "true OR NULL",
  false OR NULL AS "false OR NULL",
  NOT NULL::boolean AS "NOT NULL";

\echo '--- CHECK 制約は NULL を通す'
CREATE TEMPORARY TABLE coupons (discount integer CHECK (discount > 0));
INSERT INTO coupons VALUES (NULL);
SELECT count(*) FROM coupons;
