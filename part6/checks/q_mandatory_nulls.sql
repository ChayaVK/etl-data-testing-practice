-- rule: Q1 | quality | Fact rows with an empty mandatory column
SELECT txn_id
FROM fact_transaction
WHERE customer_key IS NULL OR txn_date IS NULL
   OR amount_inr IS NULL OR txn_type IS NULL;
