-- 強制終了の後、ページには COMMIT しなかった行も残っている
CREATE EXTENSION IF NOT EXISTS pageinspect;

SELECT
  lp,
  t_xmin,
  pg_xact_status(t_xmin::text::xid8) AS status
FROM heap_page_items(get_raw_page('products', 934))
ORDER BY lp DESC
LIMIT 3;
