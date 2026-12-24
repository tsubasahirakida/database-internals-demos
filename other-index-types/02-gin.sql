\echo '--- インデックスなし'
SELECT count(*) FROM items WHERE attrs @> '{"brand": "brand-42"}' \g /dev/null
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE attrs @> '{"brand": "brand-42"}';

CREATE INDEX items_attrs_idx ON items USING gin (attrs);
CREATE INDEX items_attrs_path_idx ON items USING gin (attrs jsonb_path_ops);
CREATE INDEX items_brand_idx ON items ((attrs ->> 'brand'));
ANALYZE items;

\echo '--- 大きさ（ページ数）'
SELECT relname, relpages FROM pg_class
WHERE relname IN ('items_attrs_idx', 'items_attrs_path_idx', 'items_brand_idx')
ORDER BY relname;

-- 1つずつ残して試す
DROP INDEX items_attrs_path_idx, items_brand_idx;
SELECT count(*) FROM items WHERE attrs @> '{"brand": "brand-42"}' \g /dev/null
\echo '--- GIN（jsonb_ops）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE attrs @> '{"brand": "brand-42"}';

\echo '--- ->> で比べると GIN は使えない'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE attrs ->> 'brand' = 'brand-42';

CREATE INDEX items_brand_idx ON items ((attrs ->> 'brand'));
ANALYZE items;
SELECT * FROM items WHERE attrs ->> 'brand' = 'brand-42' \g /dev/null
\echo '--- 式の B-tree'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE attrs ->> 'brand' = 'brand-42';

DROP INDEX items_attrs_idx, items_brand_idx;
CREATE INDEX items_attrs_path_idx ON items USING gin (attrs jsonb_path_ops);
ANALYZE items;
SELECT count(*) FROM items WHERE attrs @> '{"brand": "brand-42"}' \g /dev/null
\echo '--- GIN（jsonb_path_ops）'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE attrs @> '{"brand": "brand-42"}';
DROP INDEX items_attrs_path_idx;

-- 配列
CREATE INDEX items_tags_idx ON items USING gin (tags);
ANALYZE items;
SELECT count(*) FROM items WHERE tags @> ARRAY['sale'] \g /dev/null
\echo '--- 配列の GIN'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM items WHERE tags @> ARRAY['sale'];
DROP INDEX items_tags_idx;
