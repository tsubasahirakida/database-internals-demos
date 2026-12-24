\echo '--- 文房具（id = 2）の下を、すべてたどる'
WITH RECURSIVE tree AS (
  SELECT id, name, 1 AS depth, name AS path
  FROM categories
  WHERE id = 2
  UNION ALL
  SELECT c.id, c.name, t.depth + 1, t.path || ' > ' || c.name
  FROM categories AS c
  JOIN tree AS t ON c.parent_id = t.id
)
SELECT id, depth, path FROM tree ORDER BY path;

-- 文房具の親を、孫のボールペンにしてしまう（輪ができる）
UPDATE categories SET parent_id = 5 WHERE id = 2;

\echo '--- 輪があるまま流す（2秒で打ち切る。エラーになるのが正しい）'
SET statement_timeout = '2s';
WITH RECURSIVE tree AS (
  SELECT id, name, 1 AS depth
  FROM categories
  WHERE id = 2
  UNION ALL
  SELECT c.id, c.name, t.depth + 1
  FROM categories AS c
  JOIN tree AS t ON c.parent_id = t.id
)
SELECT count(*) FROM tree;

\echo '--- CYCLE 句で、同じ id に戻ったら止める'
WITH RECURSIVE tree AS (
  SELECT id, name
  FROM categories
  WHERE id = 2
  UNION ALL
  SELECT c.id, c.name
  FROM categories AS c
  JOIN tree AS t ON c.parent_id = t.id
) CYCLE id SET is_cycle USING path
SELECT id, name, is_cycle FROM tree;
RESET statement_timeout;

UPDATE categories SET parent_id = 1 WHERE id = 2;
