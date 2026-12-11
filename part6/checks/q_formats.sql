-- rule: Q3 | quality | Bad dates, or amounts that aren't positive
SELECT txn_id, txn_date, amount_inr
FROM fact_transaction
WHERE date(txn_date) IS NULL
   OR txn_date <> date(txn_date)
   OR amount_inr <= 0;
