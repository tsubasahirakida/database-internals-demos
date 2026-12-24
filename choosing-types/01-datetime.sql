-- 日時の型：timestamptz と timestamp
CREATE TABLE events (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  at_tz timestamptz NOT NULL,
  at_plain timestamp NOT NULL
);

\echo '--- セッションのタイムゾーンが Asia/Tokyo のときに書く'
SET TimeZone = 'Asia/Tokyo';
INSERT INTO events (at_tz, at_plain)
VALUES ('2026-12-25 09:00:00+09', '2026-12-25 09:00:00+09');
SELECT at_tz, at_plain FROM events;

\echo '--- セッションのタイムゾーンを UTC に変えて読む'
SET TimeZone = 'UTC';
SELECT at_tz, at_plain FROM events;

\echo '--- America/New_York で読む'
SET TimeZone = 'America/New_York';
SELECT at_tz, at_plain FROM events;

\echo '--- オフセットを +00 にして書いても、timestamp はそのまま数字だけ残す'
SET TimeZone = 'Asia/Tokyo';
INSERT INTO events (at_tz, at_plain)
VALUES ('2026-12-25 00:00:00+00', '2026-12-25 00:00:00+00');
SELECT id, at_tz, at_plain, at_tz = (SELECT at_tz FROM events WHERE id = 1) AS same_tz,
       at_plain = (SELECT at_plain FROM events WHERE id = 1) AS same_plain
FROM events
ORDER BY id;

\echo '--- 保存されている大きさはどちらも8バイト'
SELECT pg_column_size(at_tz) AS tz_bytes, pg_column_size(at_plain) AS plain_bytes
FROM events LIMIT 1;

\echo '--- 利用者の現地の時刻で予定を持つ：壁の時計の値と、タイムゾーン名'
CREATE TABLE reminders (
  local_at timestamp NOT NULL,
  zone text NOT NULL
);
INSERT INTO reminders VALUES
  ('2026-03-07 09:00', 'America/New_York'),
  ('2026-03-08 09:00', 'America/New_York');
SET TimeZone = 'UTC';
SELECT local_at, zone, local_at AT TIME ZONE zone AS instant FROM reminders;
