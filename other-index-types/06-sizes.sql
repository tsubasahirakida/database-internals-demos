-- 同じ created_at に、B-tree、BRIN、Hash を作る
CREATE INDEX orders_created_btree ON orders (created_at);
CREATE INDEX orders_created_brin ON orders USING brin (created_at);
CREATE INDEX orders_created_hash ON orders USING hash (created_at);

-- items に、JSONB の GIN と式の B-tree、名前の trigram
CREATE INDEX items_attrs_idx ON items USING gin (attrs);
CREATE INDEX items_attrs_path_idx ON items USING gin (attrs jsonb_path_ops);
CREATE INDEX items_brand_idx ON items ((attrs ->> 'brand'));
CREATE INDEX items_name_trgm_idx ON items USING gin (name gin_trgm_ops);

-- 範囲の GiST
CREATE INDEX bookings_during_idx ON bookings USING gist (during);

\echo '--- 大きさ'
SELECT indexrelid::regclass AS index, pg_size_pretty(pg_relation_size(indexrelid)) AS size
FROM pg_index
WHERE indexrelid::regclass::text IN (
  'orders_created_btree', 'orders_created_brin', 'orders_created_hash',
  'items_attrs_idx', 'items_attrs_path_idx', 'items_brand_idx',
  'items_name_trgm_idx', 'bookings_during_idx')
ORDER BY pg_relation_size(indexrelid) DESC;

DROP INDEX orders_created_btree, orders_created_brin, orders_created_hash,
  items_attrs_idx, items_attrs_path_idx, items_brand_idx,
  items_name_trgm_idx, bookings_during_idx;
