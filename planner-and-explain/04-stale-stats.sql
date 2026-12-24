DROP TABLE IF EXISTS jobs, owners;
SELECT setseed(0.42) \g /dev/null

CREATE TABLE owners (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name text NOT NULL
);
INSERT INTO owners (name)
SELECT 'owner-' || n FROM generate_series(1, 100000) AS n;
VACUUM ANALYZE owners;

-- 統計の変化を見るため、このテーブルは自動の VACUUM と ANALYZE を止める
CREATE TABLE jobs (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  owner_id bigint NOT NULL,
  status text NOT NULL
) WITH (autovacuum_enabled = false);

CREATE INDEX jobs_status_idx ON jobs (status);

-- 最初の10万件は、ほとんどが done
INSERT INTO jobs (owner_id, status)
SELECT 1 + floor(random() * 100000)::bigint,
  CASE WHEN n % 1000 = 0 THEN 'queued' ELSE 'done' END
FROM generate_series(1, 100000) AS n;
ANALYZE jobs;

-- そのあと、queued が50万件たまった（ANALYZE はまだ）
INSERT INTO jobs (owner_id, status)
SELECT 1 + floor(random() * 100000)::bigint, 'queued'
FROM generate_series(1, 500000) AS n;

-- 空読み
SELECT count(*) FROM jobs AS j
JOIN owners AS o ON o.id = j.owner_id
WHERE j.status = 'queued' \g /dev/null

\echo '--- ANALYZE の前'
EXPLAIN (ANALYZE, TIMING OFF)
SELECT count(*) FROM jobs AS j
JOIN owners AS o ON o.id = j.owner_id
WHERE j.status = 'queued';

ANALYZE jobs;

SELECT count(*) FROM jobs AS j
JOIN owners AS o ON o.id = j.owner_id
WHERE j.status = 'queued' \g /dev/null

\echo '--- ANALYZE の後'
EXPLAIN (ANALYZE, TIMING OFF)
SELECT count(*) FROM jobs AS j
JOIN owners AS o ON o.id = j.owner_id
WHERE j.status = 'queued';
