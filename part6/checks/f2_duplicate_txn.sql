-- rule: F2 | uniqueness | Transactions loaded more than once
SELECT txn_id, COUNT(*) AS times_loaded
FROM fact_transaction
GROUP BY txn_id
HAVING COUNT(*) > 1;
