-- 役割ごとのロールに、上限を分けて設定する（値は例）
ALTER ROLE app_web SET statement_timeout = '5s';
ALTER ROLE app_web SET idle_in_transaction_session_timeout = '30s';

DROP ROLE IF EXISTS app_batch;
CREATE ROLE app_batch LOGIN PASSWORD 'app_batch';
ALTER ROLE app_batch SET statement_timeout = '10min';
ALTER ROLE app_batch SET idle_in_transaction_session_timeout = '1min';

-- 設定は、この後に新しく開いた接続から効く
SELECT rolname, unnest(rolconfig) AS setting
FROM pg_roles WHERE rolname LIKE 'app\_%' ORDER BY rolname, setting;
