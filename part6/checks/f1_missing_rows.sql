-- rule: F1 | completeness | Transactions that never arrived in the warehouse
SELECT txn_id FROM src_transactions WHERE UPPER(status) <> 'CANCELLED'
EXCEPT
SELECT txn_id FROM fact_transaction;
