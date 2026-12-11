-- QAMadeEasy ETL & Data Testing: every query from Part 4
-- Run one query at a time: select its lines, then press Ctrl + Enter in DB Browser for SQLite.

-- [count_total] Expected rows vs loaded rows
SELECT
  (SELECT COUNT(*) FROM src_transactions
    WHERE UPPER(status) <> 'CANCELLED')           AS expected_rows,
  (SELECT COUNT(*) FROM fact_transaction)         AS loaded_rows;

-- [count_by_day] Days where the counts don't match
WITH expected AS (
  SELECT txn_date, COUNT(*) AS expected_rows
  FROM src_transactions
  WHERE UPPER(status) <> 'CANCELLED'
  GROUP BY txn_date
), loaded AS (
  SELECT txn_date, COUNT(*) AS loaded_rows
  FROM fact_transaction
  GROUP BY txn_date
)
SELECT e.txn_date, e.expected_rows, IFNULL(l.loaded_rows, 0) AS loaded_rows
FROM expected e
LEFT JOIN loaded l ON l.txn_date = e.txn_date
WHERE e.expected_rows <> IFNULL(l.loaded_rows, 0);

-- [missing] Transactions that never arrived
SELECT txn_id FROM src_transactions WHERE UPPER(status) <> 'CANCELLED'
EXCEPT
SELECT txn_id FROM fact_transaction;

-- [extra] Cancelled transactions that were loaded
SELECT f.txn_id, s.status
FROM fact_transaction f
JOIN src_transactions s ON s.txn_id = f.txn_id
WHERE UPPER(s.status) = 'CANCELLED';

-- [dup_fact] Transactions loaded more than once
SELECT txn_id, COUNT(*) AS times_loaded
FROM fact_transaction
GROUP BY txn_id
HAVING COUNT(*) > 1;

-- [dup_keys] Duplicate keys in the dimension tables
SELECT 'dim_customer.customer_key' AS key_checked,
       COUNT(*) - COUNT(DISTINCT customer_key) AS duplicates
FROM dim_customer
UNION ALL
SELECT 'dim_account.account_key',
       COUNT(*) - COUNT(DISTINCT account_key)
FROM dim_account
UNION ALL
SELECT 'dim_account.account_id',
       COUNT(*) - COUNT(DISTINCT account_id)
FROM dim_account;

-- [full_name] Names that don't follow the rule
SELECT s.customer_id,
       '[' || TRIM(s.first_name) || ' ' || TRIM(s.last_name) || ']' AS expected,
       '[' || d.full_name || ']'                                   AS loaded
FROM src_customers s
JOIN dim_customer d ON d.customer_id = s.customer_id
WHERE d.full_name <> TRIM(s.first_name) || ' ' || TRIM(s.last_name);

-- [city] Cities that don't follow the rule
SELECT s.customer_id,
       '[' || IFNULL(s.city, 'NULL') || ']'               AS source_city,
       COALESCE(NULLIF(TRIM(s.city), ''), 'UNKNOWN')      AS expected,
       '[' || d.city || ']'                               AS loaded
FROM src_customers s
JOIN dim_customer d ON d.customer_id = s.customer_id AND d.is_current = 1
WHERE d.city IS NOT COALESCE(NULLIF(TRIM(s.city), ''), 'UNKNOWN');

-- [amount] Amounts that don't match the expected INR value
WITH expected AS (
  SELECT t.txn_id, t.txn_date, t.currency, t.amount,
         CASE WHEN t.currency = 'USD'
              THEN ROUND(t.amount * r.rate_to_inr, 2)
              ELSE t.amount END AS expected_inr
  FROM src_transactions t
  LEFT JOIN src_fx_rates r ON r.rate_date = t.txn_date AND r.currency = t.currency
)
SELECT e.txn_id, e.txn_date, e.currency, e.amount,
       e.expected_inr, f.amount_inr AS loaded_inr
FROM expected e
JOIN fact_transaction f ON f.txn_id = e.txn_id
WHERE f.amount_inr <> e.expected_inr;

-- [copy_cols] Copied columns that changed on the way
SELECT f.txn_id
FROM fact_transaction f
JOIN src_transactions s ON s.txn_id = f.txn_id
WHERE f.txn_date <> s.txn_date
   OR f.txn_type <> s.txn_type
   OR f.channel  IS NOT s.channel;

-- [orphans] Transactions whose account key points to nothing
SELECT f.txn_id, f.account_key, s.account_id
FROM fact_transaction f
JOIN src_transactions s ON s.txn_id = f.txn_id
LEFT JOIN dim_account a ON a.account_key = f.account_key
WHERE a.account_key IS NULL
ORDER BY f.txn_id;

-- [dim_missing] Source accounts missing from dim_account
SELECT s.account_id, s.status
FROM src_accounts s
LEFT JOIN dim_account d ON d.account_id = s.account_id
WHERE d.account_id IS NULL;

-- [lengths] Account text values whose length changed on the way
SELECT s.account_id, s.branch AS source_branch, d.branch AS loaded_branch
FROM src_accounts s
JOIN dim_account d ON d.account_id = s.account_id
WHERE LENGTH(d.branch) <> LENGTH(s.branch)
   OR LENGTH(d.account_type) <> LENGTH(s.account_type);

-- [nulls] NULLs in mandatory fact columns
SELECT
  SUM(customer_key IS NULL) AS null_customer_key,
  SUM(txn_date     IS NULL) AS null_txn_date,
  SUM(amount_inr   IS NULL) AS null_amount,
  SUM(txn_type     IS NULL) AS null_txn_type
FROM fact_transaction;

-- [domain] Values outside the allowed lists
SELECT 'txn_type' AS column_checked, txn_type AS value, COUNT(*) AS rows
FROM fact_transaction
WHERE txn_type NOT IN ('CREDIT', 'DEBIT')
GROUP BY txn_type
UNION ALL
SELECT 'channel', channel, COUNT(*)
FROM fact_transaction
WHERE channel NOT IN ('UPI', 'CARD', 'NETBANKING', 'BRANCH')
GROUP BY channel;

-- [format] Bad dates or amounts that aren't positive
SELECT txn_id, txn_date, amount_inr
FROM fact_transaction
WHERE date(txn_date) IS NULL
   OR txn_date <> date(txn_date)
   OR amount_inr <= 0;

-- [scd_current] Customers without exactly one current row
SELECT customer_id, COUNT(*) AS current_rows
FROM dim_customer
WHERE is_current = 1
GROUP BY customer_id
HAVING COUNT(*) <> 1;

-- [scd_history] Both versions of customer 105
SELECT customer_key, customer_id, city, valid_from, valid_to, is_current
FROM dim_customer
WHERE customer_id = 105
ORDER BY valid_from;

-- [scd_lookup] Which version each of 105's transactions points to
SELECT f.txn_id, f.txn_date, d.city AS city_on_txn_date, d.valid_from
FROM fact_transaction f
JOIN dim_customer d ON d.customer_key = f.customer_key
WHERE d.customer_id = 105
ORDER BY f.txn_date;

-- [scd_type1] Versions whose date of birth differs from the source
SELECT d.customer_key, d.customer_id,
       d.date_of_birth AS loaded, s.date_of_birth AS source
FROM dim_customer d
JOIN src_customers s ON s.customer_id = d.customer_id
WHERE d.date_of_birth <> s.date_of_birth;

-- [incremental] Customers changed after the watermark but never loaded
SELECT s.customer_id, s.updated_at
FROM src_customers s
WHERE s.updated_at > '2026-12-05 01:00:00'
  AND NOT EXISTS (SELECT 1
                  FROM dim_customer d
                  WHERE d.customer_id = s.customer_id
                    AND d.loaded_at >= s.updated_at);

-- [batch] Rows per batch
SELECT batch_id, loaded_at, COUNT(*) AS rows_loaded,
       MIN(txn_date) AS first_date, MAX(txn_date) AS last_date
FROM fact_transaction
GROUP BY batch_id, loaded_at;

-- [recon] Source vs warehouse: rows and total INR
SELECT 'source (expected)' AS side, COUNT(*) AS rows,
       ROUND(SUM(CASE WHEN t.currency = 'USD' THEN t.amount * r.rate_to_inr
                      ELSE t.amount END), 2) AS total_inr
FROM src_transactions t
LEFT JOIN src_fx_rates r ON r.rate_date = t.txn_date AND r.currency = t.currency
WHERE UPPER(t.status) <> 'CANCELLED'
UNION ALL
SELECT 'warehouse (loaded)', COUNT(*), ROUND(SUM(amount_inr), 2)
FROM fact_transaction;
