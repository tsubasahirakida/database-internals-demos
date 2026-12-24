-- items を写したテーブルに、インデックスを1種類だけ作り、1万行を追加する
-- :kind は none / btree / gin / gin_path / gin_nofast / trgm のどれか
DROP TABLE IF EXISTS w;
CREATE TABLE w (LIKE items);
INSERT INTO w SELECT * FROM items;

SELECT :'kind' = 'btree' AS is_btree, :'kind' = 'gin' AS is_gin,
       :'kind' = 'gin_path' AS is_path, :'kind' = 'trgm' AS is_trgm,
       :'kind' = 'gin_nofast' AS is_nofast \gset

\if :is_nofast
CREATE INDEX w_idx ON w USING gin (attrs) WITH (fastupdate = off);
\endif

\if :is_btree
CREATE INDEX w_idx ON w ((attrs ->> 'brand'));
\endif
\if :is_gin
CREATE INDEX w_idx ON w USING gin (attrs);
\endif
\if :is_path
CREATE INDEX w_idx ON w USING gin (attrs jsonb_path_ops);
\endif
\if :is_trgm
CREATE INDEX w_idx ON w USING gin (name gin_trgm_ops);
\endif

VACUUM ANALYZE w;
CHECKPOINT;

SELECT setseed(0.42);

EXPLAIN (ANALYZE, WAL, BUFFERS OFF, COSTS OFF, TIMING OFF)
INSERT INTO w
SELECT
  100000 + n,
  'マグカップ ' || substr(md5('x' || n::text), 1, 10),
  jsonb_build_object(
    'color', (ARRAY['red','blue','green','white','black'])[1 + (random() * 4)::integer],
    'brand', 'brand-' || (1 + (random() * 999)::integer),
    'stock', (random() * 100)::integer
  ),
  ARRAY['regular']
FROM generate_series(1, 10000) AS n;

DROP TABLE w;
