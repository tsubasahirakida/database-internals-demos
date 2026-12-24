-- 全文検索の組み込み機能は、日本語を単語に分けるか
CREATE EXTENSION IF NOT EXISTS pg_trgm;

\echo '--- 英語'
SELECT to_tsvector('english', 'Transactions are isolated by snapshots');

\echo '--- 日本語'
SELECT to_tsvector('simple', 'トランザクションの分離レベルを確かめる');

\echo '--- 文の中の単語で探す'
SELECT to_tsvector('simple', 'トランザクションの分離レベルを確かめる')
       @@ plainto_tsquery('simple', '分離レベル') AS hit;
