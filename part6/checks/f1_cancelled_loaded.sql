-- rule: F1 | completeness | Cancelled transactions that were loaded
SELECT f.txn_id, s.status
FROM fact_transaction f
JOIN src_transactions s ON s.txn_id = f.txn_id
WHERE UPPER(s.status) = 'CANCELLED';
