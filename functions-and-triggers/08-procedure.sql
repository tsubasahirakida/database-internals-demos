-- 古い注文を 10,000 件ずつ cancelled にして、その都度 COMMIT する
CREATE PROCEDURE cancel_old_orders(batch_size integer)
LANGUAGE plpgsql
AS $$
DECLARE
  updated integer;
BEGIN
  LOOP
    UPDATE orders SET status = 'cancelled'
    WHERE id IN (
      SELECT id FROM orders
      WHERE status = 'pending' AND created_at < '2025-07-01 00:00+09'
      ORDER BY id
      LIMIT batch_size
    );
    GET DIAGNOSTICS updated = ROW_COUNT;
    EXIT WHEN updated = 0;
    COMMIT;
    RAISE NOTICE '% 件を確定', updated;
  END LOOP;
END
$$;

-- トランザクションの中で CALL すると、中の COMMIT は失敗する
BEGIN;
CALL cancel_old_orders(10000);
ROLLBACK;

CALL cancel_old_orders(10000);

-- 行を書いたトランザクションの番号（xmin）が、何種類あるか
SELECT status, count(*), count(DISTINCT xmin::text) AS transactions
FROM orders
GROUP BY status
ORDER BY status;
