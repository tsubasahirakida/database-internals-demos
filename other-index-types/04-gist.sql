SET timezone = 'Asia/Tokyo';

\echo '--- 範囲の重なり：インデックスなし'
SELECT count(*) FROM bookings
WHERE during && tstzrange('2025-10-01 10:00', '2025-10-01 11:00') \g /dev/null
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM bookings
WHERE during && tstzrange('2025-10-01 10:00', '2025-10-01 11:00');

CREATE INDEX bookings_during_idx ON bookings USING gist (during);
ANALYZE bookings;
SELECT count(*) FROM bookings
WHERE during && tstzrange('2025-10-01 10:00', '2025-10-01 11:00') \g /dev/null
\echo '--- 範囲の重なり：GiST'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM bookings
WHERE during && tstzrange('2025-10-01 10:00', '2025-10-01 11:00');

CREATE INDEX places_location_idx ON places USING gist (location);
ANALYZE places;
SELECT * FROM places ORDER BY location <-> point '(500,500)' LIMIT 5 \g /dev/null
\echo '--- 近い順に5件：GiST'
EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF)
SELECT * FROM places ORDER BY location <-> point '(500,500)' LIMIT 5;

DROP INDEX bookings_during_idx, places_location_idx;
