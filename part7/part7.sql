SELECT MAX(amount) AS second_highest
FROM src_transactions
WHERE currency = 'INR'
  AND amount < (SELECT MAX(amount) FROM src_transactions WHERE currency = 'INR');
SELECT DISTINCT amount
FROM (SELECT amount,
             DENSE_RANK() OVER (ORDER BY amount DESC) AS rnk
      FROM src_transactions
      WHERE currency = 'INR')
WHERE rnk = 3;
WITH ranked AS (
  SELECT rowid AS row_ref, txn_id,
         ROW_NUMBER() OVER (PARTITION BY txn_id ORDER BY rowid) AS rn
  FROM fact_transaction
)
SELECT row_ref, txn_id
FROM ranked
WHERE rn > 1;
WITH ids AS (
  SELECT txn_id,
         LEAD(txn_id) OVER (ORDER BY txn_id) AS next_id
  FROM (SELECT DISTINCT txn_id FROM fact_transaction)
)
SELECT txn_id + 1 AS gap_starts, next_id - 1 AS gap_ends
FROM ids
WHERE next_id - txn_id > 1;
SELECT c.customer_id, c.first_name
FROM src_customers c
WHERE NOT EXISTS (
  SELECT 1
  FROM src_accounts a
  JOIN src_transactions t ON t.account_id = a.account_id
  WHERE a.customer_id = c.customer_id
    AND t.txn_date >= '2026-12-08'
)
ORDER BY c.customer_id;
SELECT 'source' AS side, COUNT(*) AS rows,
       SUM(txn_id) AS sum_of_ids, ROUND(SUM(amount), 2) AS sum_of_amounts
FROM src_transactions
WHERE UPPER(status) <> 'CANCELLED' AND currency = 'INR'
UNION ALL
SELECT 'warehouse', COUNT(*), SUM(f.txn_id), ROUND(SUM(f.amount_inr), 2)
FROM fact_transaction f
JOIN src_transactions s ON s.txn_id = f.txn_id
WHERE s.currency = 'INR';
