-- 会議室の予約の重なりを、DB で禁じる
CREATE EXTENSION IF NOT EXISTS btree_gist;
SET TimeZone = 'Asia/Tokyo';
DROP TABLE IF EXISTS reservations, reservations_pg18;

CREATE TABLE reservations (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  room_id integer NOT NULL,
  during tstzrange NOT NULL CHECK (NOT isempty(during)),
  CONSTRAINT reservations_no_overlap
    EXCLUDE USING gist (room_id WITH =, during WITH &&)
);

INSERT INTO reservations (room_id, during)
VALUES (1, tstzrange('2026-12-25 10:00+09', '2026-12-25 11:00+09'));

\echo '--- 10:00〜11:00 に重なる予約'
INSERT INTO reservations (room_id, during)
VALUES (1, tstzrange('2026-12-25 10:30+09', '2026-12-25 11:30+09'));

\echo '--- ちょうど 11:00 から始まる予約と、別の部屋の同じ時間'
INSERT INTO reservations (room_id, during) VALUES
  (1, tstzrange('2026-12-25 11:00+09', '2026-12-25 12:00+09')),
  (2, tstzrange('2026-12-25 10:30+09', '2026-12-25 11:30+09'));
SELECT room_id, during FROM reservations ORDER BY room_id, during;

\echo '--- 空の範囲は、何とも重ならない。CHECK で断る'
INSERT INTO reservations (room_id, during)
VALUES (1, tstzrange('2026-12-25 10:30+09', '2026-12-25 10:30+09'));

\echo '--- 対象を書かない ON CONFLICT DO NOTHING は、排他制約でも働く'
INSERT INTO reservations (room_id, during)
VALUES (1, tstzrange('2026-12-25 10:30+09', '2026-12-25 11:30+09'))
ON CONFLICT DO NOTHING;

\echo '--- PostgreSQL 18 以降の書き方：WITHOUT OVERLAPS'
CREATE TABLE reservations_pg18 (
  room_id integer NOT NULL,
  during tstzrange NOT NULL,
  PRIMARY KEY (room_id, during WITHOUT OVERLAPS)
);
INSERT INTO reservations_pg18 VALUES
  (1, tstzrange('2026-12-25 10:00+09', '2026-12-25 11:00+09'));
INSERT INTO reservations_pg18 VALUES
  (1, tstzrange('2026-12-25 10:30+09', '2026-12-25 11:30+09'));
