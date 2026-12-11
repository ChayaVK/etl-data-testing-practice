-- rule: F3 | integrity | Transactions whose account key points to nothing
SELECT f.txn_id, f.account_key
FROM fact_transaction f
LEFT JOIN dim_account a ON a.account_key = f.account_key
WHERE a.account_key IS NULL;
