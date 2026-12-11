-- rule: F6 | transformation | Copied columns that changed on the way
SELECT f.txn_id
FROM fact_transaction f
JOIN src_transactions s ON s.txn_id = f.txn_id
WHERE f.txn_date <> s.txn_date
   OR f.txn_type <> s.txn_type
   OR f.channel IS NOT s.channel;
