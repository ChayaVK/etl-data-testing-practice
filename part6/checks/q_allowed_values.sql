-- rule: Q2 | quality | Values outside the allowed lists
SELECT txn_id, txn_type, channel
FROM fact_transaction
WHERE txn_type NOT IN ('CREDIT', 'DEBIT')
   OR channel NOT IN ('UPI', 'CARD', 'NETBANKING', 'BRANCH');
