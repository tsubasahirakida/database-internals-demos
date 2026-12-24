SET TimeZone = 'Asia/Tokyo';

BEGIN;

SELECT now() AS now, statement_timestamp() AS stmt, clock_timestamp() AS clock;

SELECT pg_sleep(2);

SELECT now() AS now, statement_timestamp() AS stmt, clock_timestamp() AS clock;

-- DEFAULT now() の列は、同じトランザクションで入れた行がすべて同じ時刻になる
CREATE TEMP TABLE logs (
  id bigint GENERATED ALWAYS AS IDENTITY,
  message text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

INSERT INTO logs (message) VALUES ('開始');
SELECT pg_sleep(1);
INSERT INTO logs (message) VALUES ('終了');

SELECT * FROM logs ORDER BY id;

ROLLBACK;
