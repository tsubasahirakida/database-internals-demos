-- jsonb_set の新しい値が SQL の NULL のとき
SELECT jsonb_set('{"name": "りんご", "price": 100}'::jsonb, '{price}', NULL) AS jsonb_set;

SELECT jsonb_set_lax('{"name": "りんご", "price": 100}'::jsonb, '{price}', NULL) AS jsonb_set_lax;
