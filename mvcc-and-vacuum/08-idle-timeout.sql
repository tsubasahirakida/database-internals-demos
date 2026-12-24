-- このセッションだけ、トランザクションを開いたまま 1秒何もしないと切る
SET idle_in_transaction_session_timeout = '1s';
\set VERBOSITY verbose
BEGIN;
SELECT count(*) FROM items;
\! sleep 2
SELECT count(*) FROM items;
