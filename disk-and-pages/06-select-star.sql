-- 1回目はテーブルの定義などを読む分が混ざるので、先に空読みしておく
SELECT * FROM notes \g /dev/null

-- SERIALIZE は、結果をクライアントへ送る形に変換する手間まで測る（PostgreSQL 17 以降）
EXPLAIN (ANALYZE, BUFFERS, SERIALIZE, COSTS OFF, TIMING OFF, SUMMARY OFF)
SELECT id FROM notes;

EXPLAIN (ANALYZE, BUFFERS, SERIALIZE, COSTS OFF, TIMING OFF, SUMMARY OFF)
SELECT * FROM notes;
